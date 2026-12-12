-- ==========================================================================
-- 4. Gruplama (14:00–14:50): COUNT, SUM, GROUP BY
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- COUNT ve SUM

SELECT COUNT(*) AS txn_count
FROM transactions;

-- COUNT(kolon) yalnızca dolu (NULL olmayan) değerleri sayar:

SELECT COUNT(*)           AS all_rows,
       COUNT(merchant_id) AS with_merchant,
       COUNT(channel)     AS with_channel
FROM transactions;

-- COUNT(DISTINCT kolon) farklı değerleri sayar. Kaç müşterinin en az bir hesabı var?

SELECT COUNT(DISTINCT customer_id) AS customers_with_account
FROM accounts;

SELECT SUM(amount) AS approved_try_purchases
FROM transactions
WHERE status   = 'APPROVED'
  AND txn_type = 'PURCHASE'
  AND currency = 'TRY';

-- Farklı para birimlerini birlikte toplamayın: TL ile doları toplamak anlamsız bir sayı verir. Bu yüzden currency = 'TRY' filtresini kullanıyoruz.

-- GROUP BY: grup başına özet

SELECT txn_type,
       COUNT(*)    AS txn_count,
       SUM(amount) AS total_amount
FROM transactions
WHERE currency = 'TRY'
GROUP BY txn_type;

-- Aylık özet için tarihi TO_CHAR ile aya çeviririz ve GROUP BY'da aynı ifadeyi tekrar yazarız:

SELECT TO_CHAR(txn_date, 'YYYY-MM') AS txn_month,
       COUNT(*)    AS txn_count,
       SUM(amount) AS total_amount
FROM transactions
WHERE currency = 'TRY'
  AND status   = 'APPROVED'
GROUP BY TO_CHAR(txn_date, 'YYYY-MM');

-- Sürüm notu: Oracle 23ai ve 26ai'de GROUP BY içinde takma ad kullanılabilir (GROUP BY txn_month). Eğitim ortamımız 26ai olduğu için burada çalışır, ama 19c'de hata verir. İş yerinde 19c kullanıyorsanız ifadeyi tekrar yazın.

-- Kanal bazında onay oranı: CASE WHEN ile yalnızca onaylananları sayarız.

SELECT channel,
       COUNT(*) AS purchases,
       SUM(CASE WHEN status = 'APPROVED' THEN 1 ELSE 0 END) AS approved,
       ROUND(100 * SUM(CASE WHEN status = 'APPROVED' THEN 1 ELSE 0 END) / COUNT(*), 1) AS approval_pct
FROM transactions
WHERE txn_type = 'PURCHASE'
GROUP BY channel;

-- Sık yapılan hata
-- SELECT'teki her kolon ya GROUP BY'da ya da bir toplama fonksiyonunun içinde olmalıdır. Bu sorgu hata verir; hata mesajını ve ipucunu okuyun:

-- (Bilerek hata veren örnek / fails on purpose)
SELECT txn_type, channel, COUNT(*) AS txn_count
FROM transactions
GROUP BY txn_type;

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 4.1 Her segmentte kaç müşteri var?



-- 4.2 Para birimi ve hesap türü kombinasyonlarına göre hesap sayısını bulun.



-- 4.3 Her ay kaç işlem reddedildi?



-- 4.4 Her üye işyeri (merchant_id) için onaylanmış TL harcama toplamını bulun.



-- 4.5 transactions tablosunda COUNT(*) ile COUNT(card_id) neden farklı?



-- 4.6 (stretch) Her kredi ürünü için kredi sayısını, toplam anaparayı ve ortalama faiz oranını (SUM / COUNT, 2 basamak) bulun.



-- 4.7 (stretch) Her kart markası için kaç banka kartı (DEBIT) ve kaç kredi kartı (CREDIT) olduğunu tek satırda iki kolon olarak gösterin.


