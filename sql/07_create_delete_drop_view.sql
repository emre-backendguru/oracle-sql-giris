-- ==========================================================================
-- 7. Nesne oluşturma (16:20–16:45): CREATE, DELETE, DROP, VIEW
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- VIEW: kayıtlı sorgu
-- 6. modüldeki sorguyu bir görünüm olarak kaydedelim. OR REPLACE, görünüm zaten varsa üzerine yazar.

CREATE OR REPLACE VIEW v_customer_txn AS
SELECT a.customer_id,
       t.txn_id,
       t.txn_date,
       t.amount,
       t.currency,
       ROW_NUMBER() OVER (PARTITION BY a.customer_id ORDER BY t.txn_date DESC) AS rn
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id;

-- Görünüm bir tablo gibi sorgulanır. Artık rn = 1 ile her müşterinin son işlemini seçebiliriz:

SELECT customer_id, txn_id, txn_date, amount, currency
FROM v_customer_txn
WHERE rn = 1;

-- CREATE TABLE ... AS SELECT
-- Bir sorgunun sonucunu yeni bir tabloya kaydeder. Aylık TL özeti:

CREATE TABLE monthly_summary AS
SELECT TO_CHAR(txn_date, 'YYYY-MM') AS txn_month,
       txn_type,
       COUNT(*)    AS txn_count,
       SUM(amount) AS total_amount
FROM transactions
WHERE currency = 'TRY'
GROUP BY TO_CHAR(txn_date, 'YYYY-MM'), txn_type;

SELECT *
FROM monthly_summary;

-- Bir tabloyu kolonlarını tek tek tanımlayarak da oluşturabiliriz. Kurulumdaki 01_create_tables.sql dosyası bu şekilde yazıldı.

CREATE TABLE watchlist (
  customer_id  NUMBER(6),
  reason       VARCHAR2(100),
  added_on     DATE
);

-- DELETE: satır silme
-- WHERE ile hangi satırların silineceğini söyleriz. Ücret satırlarını özetten silelim:

DELETE FROM monthly_summary
WHERE txn_type = 'FEE';

-- Dikkat: WHERE yazmadan çalıştırılan DELETE FROM tablo bütün satırları siler. Bu notebook her komutu otomatik onaylar (autocommit). İş yerinde SQL Developer'da DELETE'ten sonra COMMIT gerekir; vazgeçmek için ROLLBACK kullanılır.

-- DROP: nesneyi kaldırma
-- DELETE satırları siler, tablo yerinde kalır. DROP tablonun kendisini kaldırır. Görünümler DROP VIEW ile kaldırılır.

DROP TABLE watchlist;

DROP TABLE monthly_summary;

-- v_customer_txn görünümünü vaka çalışmasında kullanacağız; şimdilik silmiyoruz.

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 7.1 Onaylanmış ve 20.000 TL'nin üzerindeki işlemleri gösteren v_large_txn görünümünü oluşturun, sorgulayın, sonra DROP VIEW ile silin.



-- 7.2 Reddedilen işlemlerin kopyasıyla declined_2025 tablosunu oluşturun. Tutarı 1.000'den küçük olanları silin, kalanları sorgulayın ve tabloyu kaldırın.



-- 7.3 (stretch) Her müşterinin en son başlayan kredisini gösteren bir görünüm oluşturun ve rn = 1 ile sorgulayın.


