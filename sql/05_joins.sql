-- ==========================================================================
-- 5. Tablo birleştirme (14:50–15:40): JOIN
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- İki tablo
-- Tablolara kısa takma adlar (a, c) verip kolonları takma_ad.kolon biçiminde yazarız.

SELECT c.full_name,
       a.iban,
       a.currency
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id;

-- Oracle'da kolon takma adlarında AS kullanılabilir ama tablo takma adlarında kullanılamaz: FROM accounts a doğru, FROM accounts AS a hatalıdır.

-- Üç ve dört tablo

SELECT c.full_name,
       t.txn_date,
       t.amount,
       t.txn_type
FROM transactions t
JOIN accounts a  ON t.account_id  = a.account_id
JOIN customers c ON a.customer_id = c.customer_id;

SELECT c.full_name,
       m.merchant_name,
       m.category,
       t.amount
FROM transactions t
JOIN accounts a  ON t.account_id  = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'APPROVED';

-- İç birleştirme eşi olmayanları atar
-- 300 müşterimiz var, ama hesabı olan müşteri sayısı daha az:

SELECT COUNT(*) AS all_customers
FROM customers;

SELECT COUNT(DISTINCT c.customer_id) AS customers_with_account
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id;

-- İşlemlerde de aynısı olur: üye işyeri olmayan işlemler (transfer, ATM, ücret) merchants ile birleşince düşer.

SELECT COUNT(*) AS txn_with_merchant
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id;

-- Döviz kuruyla TL karşılığı
-- Döviz cinsinden harcamaları işlem gününün kuruyla TL'ye çevirelim. Birleştirme koşulunda iki kolon var:

SELECT t.txn_id,
       t.txn_date,
       t.amount,
       t.currency,
       r.try_rate,
       ROUND(t.amount * r.try_rate, 2) AS amount_try
FROM transactions t
JOIN fx_rates r ON r.currency  = t.currency
               AND r.rate_date = TRUNC(t.txn_date)
WHERE t.txn_type = 'PURCHASE';

-- JOIN ve GROUP BY birlikte
-- Segment başına onaylanmış TL harcama:

SELECT c.segment,
       COUNT(*)      AS purchases,
       SUM(t.amount) AS total_try
FROM transactions t
JOIN accounts a  ON t.account_id  = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.txn_type = 'PURCHASE'
  AND t.status   = 'APPROVED'
  AND t.currency = 'TRY'
GROUP BY c.segment;

-- Sık yapılan hata
-- İki tabloda da bulunan bir kolonu takma adsız yazarsak Oracle hangisini kastettiğimizi bilemez:

-- (Bilerek hata veren örnek / fails on purpose)
SELECT customer_id, iban
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id;

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 5.1 Her kart için card_id, card_type, hesabın IBAN'ı ve para birimini gösterin.



-- 5.2 Kredileri müşterinin adı ve segmentiyle birlikte listeleyin.



-- 5.3 Her üye işyeri kategorisi için onaylanmış TL harcama toplamını bulun.



-- 5.4 Her müşterinin kaç hesabı var? Ad soyadıyla gösterin.



-- 5.5 Aralık 2025'teki döviz cinsinden harcamaları TL karşılığıyla listeleyin.



-- 5.6 (stretch) Banka kodu başına (IBAN'ın 5–9. karakterleri) onaylanmış TL harcama toplamını bulun.



-- 5.7 (stretch) Döviz kuru birleştirmesini bütün harcamalara uygularsak TL harcamalara ne olur? Neden?


