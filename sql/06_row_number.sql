-- ==========================================================================
-- 6. Satır numaralandırma (15:50–16:20): ROW_NUMBER
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- Bütün satırlarda numaralandırma
-- En büyük TL harcama 1 numarayı alır:

SELECT txn_id,
       amount,
       ROW_NUMBER() OVER (ORDER BY amount DESC) AS rn
FROM transactions
WHERE txn_type = 'PURCHASE'
  AND currency = 'TRY';

-- Buradaki ORDER BY yalnızca numaralandırmanın sırasını belirler. Sonuç satırlarının ekrandaki sırası garanti değildir.

-- PARTITION BY: her grupta yeniden başla
-- Her müşterinin işlemlerini en yeniden en eskiye numaralandıralım:

SELECT a.customer_id,
       t.txn_id,
       t.txn_date,
       t.amount,
       ROW_NUMBER() OVER (PARTITION BY a.customer_id ORDER BY t.txn_date DESC) AS rn
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id;

-- Her kategorideki en büyük harcamalar:

SELECT m.category,
       m.merchant_name,
       t.amount,
       ROW_NUMBER() OVER (PARTITION BY m.category ORDER BY t.amount DESC) AS rn
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.txn_type = 'PURCHASE'
  AND t.currency = 'TRY';

-- Yalnızca rn = 1 satırlarını nasıl seçeriz?
-- WHERE, SELECT'ten önce çalıştığı için rn takma adını göremez. Bu sorgu hata verir:

-- (Bilerek hata veren örnek / fails on purpose)
SELECT a.customer_id,
       t.txn_id,
       ROW_NUMBER() OVER (PARTITION BY a.customer_id ORDER BY t.txn_date DESC) AS rn
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
WHERE rn = 1;

-- Çözüm bir sonraki modülde: sorguyu bir VIEW olarak kaydedip filtreyi onun üzerinde yazacağız.

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 6.1 Her müşterinin hesaplarını açılış tarihine göre numaralandırın (en eski hesap 1).



-- 6.2 Her kredi ürünü içinde kredileri anaparaya göre büyükten küçüğe numaralandırın.



-- 6.3 (stretch) Her kategoride üye işyerlerini onaylanmış TL harcama toplamına göre numaralandırın.


