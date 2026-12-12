-- ==========================================================================
-- 3. Satır fonksiyonları (12:10–13:00): SUBSTR, ROUND, TRUNC, TO_CHAR, CASE WHEN
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- SUBSTR: metinden parça
-- SUBSTR(metin, başlangıç, uzunluk). Türk IBAN'ında ilk 2 karakter ülke kodu, 5–9. karakterler banka kodudur.

SELECT iban,
       SUBSTR(iban, 1, 2) AS country,
       SUBSTR(iban, 5, 5) AS bank_code
FROM accounts;

-- ROUND ve TRUNC ile sayılar
-- ROUND yuvarlar, TRUNC keser. İkinci değer ondalık basamak sayısıdır; negatif değer onlar, yüzler basamağına yuvarlar.

SELECT ROUND(1234.567, 2)  AS round_2,
       TRUNC(1234.567, 2)  AS trunc_2,
       ROUND(1234.567)     AS round_0,
       ROUND(1234.567, -2) AS round_minus_2
FROM dual;

-- Kredilerin aylık faiz tutarını kuruşa yuvarlayalım:

SELECT loan_id,
       principal,
       annual_rate,
       ROUND(principal * annual_rate / 100 / 12, 2) AS monthly_interest
FROM loans;

-- TRUNC ile tarihler
-- TRUNC(tarih) saati atar; TRUNC(tarih, 'MM') ayın ilk gününü verir.

SELECT txn_id,
       txn_date,
       TRUNC(txn_date)       AS txn_day,
       TRUNC(txn_date, 'MM') AS month_start
FROM transactions
WHERE txn_id <= 5000010;

-- 2. modüldeki 31 Mart sorununu çözelim. TRUNC saati attığı için BETWEEN artık günün tamamını kapsar:

SELECT txn_id, txn_date, amount
FROM transactions
WHERE TRUNC(txn_date) BETWEEN DATE '2025-03-30' AND DATE '2025-03-31';

-- TO_CHAR ile biçimlendirme
-- Tarihleri ve sayıları istediğimiz biçimde metne çevirir. Üçüncü değer dil ve ayraç ayarlarını belirler.

SELECT txn_date,
       TO_CHAR(txn_date, 'YYYY-MM')            AS txn_month,
       TO_CHAR(txn_date, 'DD.MM.YYYY HH24:MI')  AS tr_format,
       TO_CHAR(txn_date, 'FMDay', 'NLS_DATE_LANGUAGE=TURKISH') AS day_name
FROM transactions
WHERE txn_id <= 5000010;

-- Tutarları Türk biçiminde (binlik ayraç nokta, ondalık ayraç virgül) gösterelim:

SELECT card_id,
       credit_limit,
       TO_CHAR(credit_limit, 'FM999G999G990D00', 'NLS_NUMERIC_CHARACTERS='',.''') AS limit_tr
FROM cards
WHERE card_type = 'CREDIT';

-- TO_CHAR'ın sonucu metindir: hesaplama için değil, gösterim için kullanın.

-- CASE WHEN: koşula göre değer
-- İlk doğru koşulun değeri döner; hiçbiri doğru değilse ELSE kullanılır.

SELECT txn_id,
       amount,
       CASE
         WHEN amount < 500  THEN 'SMALL'
         WHEN amount < 5000 THEN 'MEDIUM'
         ELSE 'LARGE'
       END AS amount_band
FROM transactions
WHERE txn_type = 'PURCHASE'
  AND currency = 'TRY';

-- Bir kolonun değerlerini çevirmek için kısa yazım:

SELECT DISTINCT status,
       CASE status
         WHEN 'APPROVED' THEN 'Onaylandı'
         WHEN 'DECLINED' THEN 'Reddedildi'
         ELSE 'İptal edildi'
       END AS status_tr
FROM transactions;

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 3.1 Her hesabın IBAN'ını ve son 16 karakterini (hesap numarası) account_number adıyla gösterin.



-- 3.2 Her işlemin ayını YYYY-MM biçiminde gösterin.



-- 3.3 Her kredi için aylık anapara ödemesini (anapara / vade) kuruşa yuvarlayarak hesaplayın.



-- 3.4 Kredileri faiz oranına göre etiketleyin: 50 ve üstü HIGH, 40 ve üstü MEDIUM, diğerleri LOW.



-- 3.5 Mart 2025'te reddedilen kart harcamalarını TRUNC ve BETWEEN ile bulun (31 Mart dahil).



-- 3.6 (stretch) Hesap açılış tarihlerini Türkçe ay adıyla gösterin (ör. 15 Mart 2024).



-- 3.7 (stretch) İşlemleri saate göre sınıflandırın: 06:00–11:59 MORNING, 12:00–17:59 AFTERNOON, 18:00–23:59 EVENING, diğerleri NIGHT.


