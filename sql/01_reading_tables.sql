-- ==========================================================================
-- 1. Tablo okuma (10:20–11:00): SELECT, FROM, AS, DISTINCT
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- Bütün kolonlar: SELECT *

SELECT *
FROM merchants;

-- Seçili kolonlar
-- Sadece ihtiyacımız olan kolonları virgülle ayırarak yazarız.

SELECT merchant_name, category
FROM merchants;

-- AS ile takma ad
-- Sonuç tablosundaki kolon adını değiştirir.

SELECT full_name AS customer_name,
       segment   AS customer_segment
FROM customers;

-- Hesaplanan kolonlar
-- SELECT listesinde hesap da yapabiliriz. Yıllık faiz tutarı = anapara × faiz oranı / 100:

SELECT loan_id,
       principal,
       annual_rate,
       principal * annual_rate / 100 AS yearly_interest
FROM loans;

-- DISTINCT: tekrarları ayıkla

SELECT DISTINCT currency
FROM accounts;

-- Şimdi şehirlere bakalım. Aynı şehrin farklı yazımlarını ve boş (null) değerleri fark ettiniz mi? Gerçek verilerde bu çok sık görülür.

SELECT DISTINCT city
FROM customers;

-- DISTINCT birden fazla kolonda kombinasyonları ayıklar:

SELECT DISTINCT account_type, currency
FROM accounts;

-- dual tablosu
-- Oracle'da her SELECT bir FROM ister. Bir tablodan okumadan hesap yapmak için tek satırlık dual tablosunu kullanırız.

SELECT 1500 * 12 AS yearly_fee
FROM dual;

-- Sürüm notu: Oracle 23ai ve 26ai'de FROM dual yazmak zorunlu değildir, 19c'de zorunludur. Bu eğitimde her iki sürümde de çalışan biçimi kullanıyoruz.

-- --------------------------------------------------------------------------
-- Alıştırmalar (çözümler: solutions/solutions.sql)
-- --------------------------------------------------------------------------

-- 1.1 Kartların card_id, card_type ve brand kolonlarını listeleyin.



-- 1.2 İşlemlerde hangi işlem türleri (txn_type) var?



-- 1.3 Hangi kanallar (channel) kullanılıyor? Sonuçta neden bir (null) satırı var?



-- 1.4 Üye işyerlerinin adını merchant, kategorisini sector adıyla gösterin.



-- 1.5 (stretch) Her işlem türünde hangi durumlar (status) görülüyor?



-- 1.6 (stretch) Her kredi için aylık faiz oranını (yıllık oran / 12) hesaplayıp monthly_rate adıyla gösterin.


