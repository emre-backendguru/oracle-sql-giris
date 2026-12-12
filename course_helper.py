"""
course_helper.py - Oracle SQL'e Giris egitimi icin yardimci araclar.

Participants only write SQL. This module hides the Python plumbing:

    import course_helper as ch
    ch.connect()          # asks for the FreeSQL username and password, then connects
    %%sql                 # first line of a cell: the SQL below runs, results show as a table
    ch.setup_database()   # creates the 7 course tables and loads the data (00_setup)
    df = ch.query("SELECT ...")   # optional: get a result as a pandas DataFrame

The connection uses autocommit, so INSERT/UPDATE/DELETE results stay without COMMIT.
Error messages are explained in Turkish with a hint for the most common mistakes.
"""

from __future__ import annotations

import getpass
import glob
import json
import os
import re
from pathlib import Path

DEFAULT_DSN = "tcps://db.freesql.com:2484/26ai_un3c1"
DEFAULT_MAX_ROWS = 50
COURSE_TABLES = ["customers", "merchants", "accounts", "cards", "transactions", "loans", "fx_rates"]

_HERE = Path(__file__).resolve().parent
_state = {"conn": None, "user": None, "setup_ok": None}

# Turkish hints for the errors beginners meet most often.
_HINTS = {
    "ORA-00001": "Aynı anahtarla bir kayıt zaten var (benzersizlik kısıtı).",
    "ORA-00904": "Kolon adı bulunamadı. Yazımı kontrol edin. SELECT'te verdiğiniz takma adlar (AS) WHERE içinde kullanılamaz.",
    "ORA-00907": "Sağ parantez eksik.",
    "ORA-00918": "Kolon adı birden fazla tabloda var. Önüne tablo adını veya takma adını yazın (ör. t.account_id).",
    "ORA-00923": "FROM beklenen yerde değil. SELECT listesindeki virgülleri kontrol edin.",
    "ORA-00933": "Komut düzgün bitmiyor. Fazladan bir kelime veya eksik bir virgül olabilir.",
    "ORA-00936": "Bir ifade eksik. Bir kolon ya da değer unutulmuş olabilir.",
    "ORA-00937": "COUNT/SUM ile birlikte seçtiğiniz her kolon GROUP BY içinde de olmalı.",
    "ORA-00942": "Tablo veya görünüm bulunamadı. Adını kontrol edin; 00_setup notebook'unu çalıştırdınız mı?",
    "ORA-00955": "Bu ad zaten kullanılıyor. Önce DROP ile silin ya da başka bir ad seçin.",
    "ORA-00979": "SELECT'teki bu kolonu GROUP BY'a da ekleyin.",
    "ORA-01017": "Kullanıcı adı veya şifre hatalı. FreeSQL'de Connect → Regenerate ile yeni şifre alın.",
    "ORA-01031": "Bu işlem için yetkiniz yok.",
    "ORA-01400": "NOT NULL bir kolona boş değer yazılamaz.",
    "ORA-01722": "Geçersiz sayı: bir metin sayıya çevrilemedi.",
    "ORA-01843": "Geçersiz ay değeri.",
    "ORA-01861": "Tarih metni beklenen biçimle eşleşmiyor. DATE '2025-03-01' biçimini kullanın.",
    "ORA-02292": "Bu kayda bağlı başka kayıtlar var (yabancı anahtar). Önce bağlı kayıtları silin.",
    "ORA-12514": "Servis adı bulunamadı. FreeSQL Connect panelindeki servis adını kontrol edin.",
    "DPY-1001": "Bağlantı yok. Önce ch.connect() hücresini çalıştırın.",
    "DPY-4011": "Bağlantı koptu. ch.connect() hücresini yeniden çalıştırın.",
    "DPY-6001": "Servis adı bulunamadı. FreeSQL Connect panelindeki servis adını kontrol edin.",
    "DPY-6005": "Veritabanına ulaşılamadı. Sağdaki panelde Session options → Internet açık mı?",
}

_PLSQL_START = re.compile(
    r"^(BEGIN|DECLARE|CREATE\s+(OR\s+REPLACE\s+)?(PROCEDURE|FUNCTION|PACKAGE|TRIGGER|TYPE))\b",
    re.IGNORECASE,
)


# ---------------------------------------------------------------------------
# SQL splitting (SQL*Plus style: ";" ends a statement, a "/" line ends PL/SQL)
# ---------------------------------------------------------------------------
def _strip_leading_comments(text: str) -> str:
    text = text.lstrip()
    while True:
        if text.startswith("--"):
            nl = text.find("\n")
            text = "" if nl == -1 else text[nl + 1:].lstrip()
        elif text.startswith("/*"):
            end = text.find("*/")
            text = "" if end == -1 else text[end + 2:].lstrip()
        else:
            return text


def _is_plsql(text: str) -> bool:
    return bool(_PLSQL_START.match(_strip_leading_comments(text)))


def _push(statements: list, chars: list) -> None:
    # Leading comments are dropped so the driver always sees the real first keyword.
    stmt = _strip_leading_comments("".join(chars)).strip()
    if stmt:
        statements.append(stmt)


def split_sql(text: str) -> list:
    """Split a script into statements, ignoring ';' inside quotes and comments."""
    statements, cur = [], []
    in_str = in_block_comment = False
    for line in text.splitlines(keepends=True):
        if not (in_str or in_block_comment) and line.strip() == "/":
            _push(statements, cur)
            cur = []
            continue
        in_line_comment = False
        i = 0
        while i < len(line):
            ch = line[i]
            nxt = line[i + 1] if i + 1 < len(line) else ""
            if in_line_comment:
                cur.append(ch)
            elif in_block_comment:
                cur.append(ch)
                if ch == "*" and nxt == "/":
                    cur.append(nxt)
                    i += 1
                    in_block_comment = False
            elif in_str:
                cur.append(ch)
                if ch == "'":
                    if nxt == "'":
                        cur.append(nxt)
                        i += 1
                    else:
                        in_str = False
            elif ch == "-" and nxt == "-":
                in_line_comment = True
                cur.append(ch)
            elif ch == "/" and nxt == "*":
                in_block_comment = True
                cur.append(ch)
            elif ch == "'":
                in_str = True
                cur.append(ch)
            elif ch == ";" and not _is_plsql("".join(cur)):
                _push(statements, cur)
                cur = []
            else:
                cur.append(ch)
            i += 1
    _push(statements, cur)
    return statements


# ---------------------------------------------------------------------------
# Errors and messages
# ---------------------------------------------------------------------------
def _error_text(exc: Exception) -> tuple:
    err = exc.args[0] if exc.args else exc
    code = getattr(err, "full_code", "") or ""
    message = getattr(err, "message", "") or str(exc)
    if not code:
        found = re.search(r"\b(ORA|DPY)-\d{4,5}\b", message)
        code = found.group(0) if found else ""
    return code, message.strip().splitlines()[0] if message.strip() else str(exc)


def _print_error(exc: Exception, statement: str | None = None) -> None:
    code, first_line = _error_text(exc)
    print(f"❌ Hata: {first_line}")
    hint = _HINTS.get(code)
    if hint:
        print(f"💡 {hint}")
    if statement:
        preview = " ".join(statement.split())
        print(f"   Komut: {preview[:120]}{'…' if len(preview) > 120 else ''}")


def _done_message(statement: str, rowcount: int) -> str:
    body = _strip_leading_comments(statement)
    words = body.split()
    first = words[0].upper() if words else ""
    if _is_plsql(body):
        return "✅ PL/SQL bloğu çalıştı."
    if first in ("INSERT", "UPDATE", "DELETE", "MERGE"):
        return f"✅ {first}: {rowcount} satır etkilendi."
    ddl = re.match(r"^(CREATE(?:\s+OR\s+REPLACE)?|DROP|ALTER|TRUNCATE)\s+(\w+)\s+([\w.$#\"]+)", body, re.IGNORECASE)
    if ddl:
        verb = " ".join(ddl.group(1).upper().split())
        return f"✅ {verb} {ddl.group(2).upper()} {ddl.group(3)} tamamlandı."
    return f"✅ {first or 'Komut'} tamamlandı."


# ---------------------------------------------------------------------------
# Connection
# ---------------------------------------------------------------------------
def connect(user: str | None = None, password: str | None = None, dsn: str | None = None) -> None:
    """Connect to the participant's FreeSQL schema. Asks for missing values."""
    import oracledb

    user = (user or os.environ.get("FREESQL_USER") or input("FreeSQL kullanıcı adınız: ")).strip()
    password = password or os.environ.get("FREESQL_PASSWORD") or getpass.getpass("FreeSQL şifreniz: ")
    dsn = dsn or os.environ.get("FREESQL_DSN") or DEFAULT_DSN
    try:
        conn = oracledb.connect(user=user, password=password, dsn=dsn)
    except oracledb.Error as exc:
        _print_error(exc)
        return None
    conn.autocommit = True
    _state.update(conn=conn, user=user)
    print(f"✅ Bağlandınız: {user} · Oracle {conn.version}")
    return None


def connection():
    """The open connection, for anyone who wants to use python-oracledb directly."""
    return _state["conn"]


def _require_conn():
    if _state["conn"] is None:
        print("❌ Henüz bağlı değilsiniz.")
        print("💡 Önce ch.connect() hücresini çalıştırın.")
        return None
    return _state["conn"]


# ---------------------------------------------------------------------------
# Running SQL
# ---------------------------------------------------------------------------
def _for_display(df):
    """Copy for display only: NULLs shown as (null) like SQL Developer, rows numbered from 1."""
    import pandas as pd

    columns = []
    for i in range(df.shape[1]):  # positional, because a join can return duplicate column names
        col = df.iloc[:, i]
        if col.isna().any():
            # An integer column with NULLs arrives as float (700001.0); show it as integers again.
            if pd.api.types.is_float_dtype(col) and (col.dropna() % 1 == 0).all():
                col = col.astype("Int64")
            col = col.astype(object).where(col.notna(), "(null)")
        columns.append(col)
    out = pd.concat(columns, axis=1) if columns else df.copy()
    out.index = range(1, len(out) + 1)
    return out


def _show(df, max_rows: int) -> None:
    from IPython.display import display

    n = len(df)
    if n == 0:
        print("ℹ️ Sorgu çalıştı ama hiç satır dönmedi (0 satır).")
        return
    display(_for_display(df.head(max_rows)))
    note = f" (ilk {max_rows} satır gösteriliyor)" if n > max_rows else ""
    print(f"{n} satır{note}")


def run(sql_text: str, max_rows: int = DEFAULT_MAX_ROWS, show: bool = True):
    """Run one or more statements. Shows results; returns the last result as a DataFrame."""
    import oracledb
    import pandas as pd

    conn = _require_conn()
    if conn is None:
        return None
    statements = split_sql(sql_text)
    if not statements:
        print("ℹ️ Çalıştırılacak SQL bulunamadı.")
        return None
    last = None
    for stmt in statements:
        with conn.cursor() as cur:
            try:
                cur.execute(stmt)
            except oracledb.Error as exc:
                _print_error(exc, stmt if len(statements) > 1 else None)
                return None
            if cur.description:
                columns = [d[0] for d in cur.description]
                last = pd.DataFrame(cur.fetchall(), columns=columns)
                if show:
                    _show(last, max_rows)
            elif show:
                print(_done_message(stmt, cur.rowcount))
    return last


def query(sql_text: str):
    """Run a query quietly and return the result as a pandas DataFrame."""
    return run(sql_text, show=False)


def show_diagram(name: str) -> None:
    """Show diagrams/<name>.gif (animated) or .png from the course dataset."""
    import base64
    from IPython.display import HTML, display

    for ext, mime in (("gif", "image/gif"), ("png", "image/png")):
        path = _find(f"diagrams/{name}.{ext}") or _find(f"{name}.{ext}")
        if path:
            data = base64.b64encode(path.read_bytes()).decode("ascii")
            display(HTML(f'<img src="data:{mime};base64,{data}" alt="{name}" style="max-width:100%">'))
            return
    print(f"ℹ️ Diyagram bulunamadı: {name}")


def _register_magic() -> None:
    try:
        from IPython import get_ipython
        from IPython.core.magic import register_line_cell_magic
    except ImportError:
        return
    if get_ipython() is None:
        return

    @register_line_cell_magic
    def sql(line, cell=None):
        """%%sql (optionally %%sql 200 to show up to 200 rows) or %sql <one statement>."""
        if cell is None:
            run(line)
            return None
        arg = line.strip()
        run(cell, max_rows=int(arg) if arg.isdigit() else DEFAULT_MAX_ROWS)
        return None


# ---------------------------------------------------------------------------
# Course database setup
# ---------------------------------------------------------------------------
def _find(name: str):
    candidates = [_HERE / name, _HERE / "setup" / name, _HERE.parent / "setup" / name]
    candidates += [Path(p) for p in sorted(glob.glob(f"/kaggle/input/**/{name}", recursive=True))]
    for path in candidates:
        if path.is_file():
            return path
    return None


def _execute_script(conn, path: Path, label: str, report_every: int = 0) -> bool:
    import oracledb

    statements = split_sql(path.read_text(encoding="utf-8"))
    for i, stmt in enumerate(statements, start=1):
        with conn.cursor() as cur:
            try:
                cur.execute(stmt)
            except oracledb.Error as exc:
                print(f"❌ {label} sırasında hata (komut {i}/{len(statements)}).")
                _print_error(exc, stmt)
                return False
        if report_every and i % report_every == 0:
            print(f"   … {i}/{len(statements)} komut")
    return True


def setup_database() -> None:
    """Create the 7 course tables, load the data and check the result. Safe to re-run."""
    import oracledb
    import pandas as pd

    conn = _require_conn()
    if conn is None:
        _state['setup_ok'] = False
        return None
    create_sql, load_sql = _find("01_create_tables.sql"), _find("02_load_data.sql")
    counts_file = _find("expected_counts.json")
    if not (create_sql and load_sql):
        print("❌ Kurulum dosyaları bulunamadı (01_create_tables.sql, 02_load_data.sql).")
        print("💡 Sağdaki panelde Input bölümüne eğitim veri setinin ekli olduğundan emin olun.")
        _state['setup_ok'] = False
        return None

    print("1/3 Tablolar oluşturuluyor…")
    if not _execute_script(conn, create_sql, "Tablo oluşturma"):
        _state['setup_ok'] = False
        return None
    print("2/3 Veri yükleniyor (1–2 dakika)…")
    if not _execute_script(conn, load_sql, "Veri yükleme", report_every=10):
        _state['setup_ok'] = False
        return None

    print("3/3 Kontrol ediliyor…")
    expected = json.loads(counts_file.read_text()) if counts_file else {}
    rows, all_ok = [], True
    for table in COURSE_TABLES:
        with conn.cursor() as cur:
            cur.execute(f"SELECT COUNT(*) FROM {table}")
            found = cur.fetchone()[0]
        want = expected.get(table)
        ok = want is None or found == want
        all_ok &= ok
        rows.append({"Tablo": table, "Beklenen": want, "Bulunan": found, "Durum": "✅" if ok else "❌"})

    view_ok = True
    try:
        with conn.cursor() as cur:
            cur.execute("CREATE VIEW setup_check_v AS SELECT 1 AS x FROM dual")
            cur.execute("SELECT x FROM setup_check_v")
            cur.fetchall()
            cur.execute("DROP VIEW setup_check_v")
    except oracledb.Error as exc:
        view_ok = False
        print("❌ Görünüm (VIEW) oluşturulamadı; 7. modül için bu yetki gerekiyor.")
        _print_error(exc)

    from IPython.display import display
    display(pd.DataFrame(rows))
    if all_ok and view_ok:
        print("🎉 Hazırsınız! Tablolar ve veri yüklendi. Bu ekranın görüntüsünü eğitmene gönderebilirsiniz.")
        _state['setup_ok'] = True
        return None
    print("⚠️ Kurulum tamamlanamadı. Hücreyi bir kez daha çalıştırın; sorun sürerse ekran görüntüsünü eğitmene gönderin.")
    _state['setup_ok'] = False
    return None


_register_magic()
