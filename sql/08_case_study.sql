-- ==========================================================================
-- Vaka çalışması: Müşteri harcama profili
-- FreeSQL worksheet: run one statement with Ctrl+Enter, or the whole file with Run Script.
-- Works on Oracle 19c and 23ai/26ai.
-- ==========================================================================

-- Pazarlama ekibi her müşteri için kısa bir harcama profili istiyor. Bugün öğrendiklerinizin hepsini kullanarak
-- adım adım oluşturun. Çözümler eğitimden sonra paylaşılacak.
--
-- Profilde olacaklar: ad soyad, segment, onaylanmış TL harcama sayısı ve toplamı (Türk biçiminde),
-- en çok harcanan kategori, son işlem tarihi ve harcamaya göre bir etiket.

-- C.1 Her müşteri için onaylanmış TL harcama sayısını ve toplamını bulan v_customer_spend görünümünü oluşturun ve sorgulayın.



-- C.2 Her müşteri ve kategori için onaylanmış TL harcama toplamını bulun.



-- C.3 C.2'yi ROW_NUMBER ile v_customer_category görünümü olarak kaydedin ve her müşterinin en çok harcadığı kategoriyi bulun.



-- C.4 Her müşterinin son işleminin tarihini 7. modüldeki v_customer_txn görünümünden alıp DD.MM.YYYY biçiminde gösterin.



-- C.5 Hepsini birleştirip customer_profile tablosuna kaydedin: ad soyad, segment, harcama sayısı, Türk biçiminde toplam, en çok harcanan kategori, son işlem tarihi ve etiket (VIP ≥ 100.000 TL, ACTIVE ≥ 20.000 TL, diğerleri REGULAR).


