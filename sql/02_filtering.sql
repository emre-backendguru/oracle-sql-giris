-- ==========================================================================
-- 2. Filtreleme (11:00–12:00): WHERE, AND, IN, NOT IN, BETWEEN, LIKE
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- Eşitlik ve karşılaştırma
-- Metin ve tarih değerleri tek tırnak içinde yazılır. Metin karşılaştırması büyük-küçük harfe duyarlıdır: 'declined' ile 'DECLINED' farklıdır.

SELECT txn_id, txn_date, amount, status
FROM transactions
WHERE status = 'DECLINED';

SELECT loan_id, product, principal
FROM loans
WHERE principal > 3000000;

-- Diğer karşılaştırmalar: = ve <> (eşit değil).

-- AND: koşulların hepsi doğru olmalı

SELECT txn_id, txn_date, amount, channel
FROM transactions
WHERE status   = 'DECLINED'
  AND txn_type = 'PURCHASE'
  AND amount   > 10000;

-- IN ve NOT IN: bir listeye göre filtre

SELECT full_name, city, segment
FROM customers
WHERE segment IN ('AFFLUENT', 'PRIVATE');

SELECT account_id, iban, currency
FROM accounts
WHERE currency NOT IN ('TRY');

-- BETWEEN: bir aralık (iki uç da dahil)

SELECT loan_id, product, principal
FROM loans
WHERE principal BETWEEN 500000 AND 1000000;

-- Tarihlerle çalışmak
-- Tarih sabiti DATE 'YYYY-AA-GG' biçiminde yazılır. txn_date kolonu tarihin yanında saati de tutar. 31 Mart'ın bütün işlemleri:

SELECT txn_id, txn_date, amount
FROM transactions
WHERE txn_date >= DATE '2025-03-31'
  AND txn_date <  DATE '2025-04-01';

-- Şimdi Mart ayını BETWEEN ile arayıp yalnızca 31 Mart satırlarına bakalım. DATE '2025-03-31' o günün 00:00'ıdır; günün geri kalanı aralığın dışında kalır:

SELECT txn_id, txn_date, amount
FROM transactions
WHERE txn_date BETWEEN DATE '2025-03-01' AND DATE '2025-03-31'
  AND txn_date >= DATE '2025-03-31';

-- Hiç satır dönmedi: 31 Mart'ın işlemleri kayboldu! 3. modülde bunu TRUNC ile düzelteceğiz.

-- LIKE: metin deseni
-- % herhangi sayıda karakter, _ tam olarak bir karakter demektir.

SELECT merchant_name, category
FROM merchants
WHERE merchant_name LIKE '%Market';

-- IBAN'ın 5–9. karakterleri banka kodudur. 00901 kodlu bankadaki hesaplar:

SELECT account_id, iban
FROM accounts
WHERE iban LIKE 'TR0000901%';

-- LIKE da büyük-küçük harfe duyarlıdır: bu sorgu ISTANBUL yazımını yakalamaz.

SELECT DISTINCT city
FROM customers
WHERE city LIKE '%stanbul';

-- NOT IN ve NULL tuzağı
-- Listede bir tane bile NULL varsa NOT IN hiç satır döndürmez. Çünkü city <> NULL karşılaştırmasının sonucu ne doğru ne yanlıştır: bilinmez.

SELECT full_name, city
FROM customers
WHERE city NOT IN ('Ankara', 'İzmir', NULL);

-- Bir değerin boş olup olmadığını kontrol etmek için IS NULL kullanılır. Bu eğitimin kapsamı dışında, ama bilmekte fayda var.

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 2.1 Mart 2025'te reddedilen (DECLINED) kart harcamalarını (PURCHASE) listeleyin.



-- 2.2 Ankara ya da İzmir'de yaşayan, AFFLUENT veya PRIVATE segmentindeki müşterileri bulun.



-- 2.3 00903 kodlu bankadaki hesapları bulun.



-- 2.4 Limiti 50.000 ile 100.000 TL arasında olan kredi kartlarını (CREDIT) listeleyin.



-- 2.5 Harcama (PURCHASE) ya da iade (REFUND) olmayan işlemleri listeleyin. Bu işlemlerin merchant_id değerinde ne görüyorsunuz?



-- 2.6 (stretch) Yazımı ne olursa olsun bütün İstanbul müşterilerini bulun.



-- 2.7 (stretch) Adı A ile başlayan ve 1 Ocak 1990 ya da sonrasında doğmuş müşterileri bulun.


