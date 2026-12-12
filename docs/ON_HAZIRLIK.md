# Oracle SQL'e Giriş — Ön Hazırlık Rehberi

**Eğitim:** 28 Aralık 2026, Pazartesi · 10:00–13:00 ve 14:00–17:00 (Türkiye saati), çevrim içi  
**Ön hazırlığın son günü:** 23 Aralık 2026, Çarşamba  
**Süre:** yaklaşık 20 dakika

Eğitimde her katılımcı kendi Oracle veritabanı şemasında, tarayıcıdan çalışacak. Bilgisayarınıza bir şey kurmanız gerekmiyor. Bu rehberdeki adımlar, eğitim sabahı herkesin hazır başlamasını sağlıyor. Kurulumun sorunsuz olduğunu görmemiz için son adımdaki ekran görüntüsünü bize gönderin.

## Neye ihtiyacınız var?

- Chrome ya da Edge tarayıcı
- Kaggle hesabınız (zaten var)
- Telefonunuz (Kaggle doğrulaması için bir kez)
- Ücretsiz bir Oracle hesabı (FreeSQL için; aşağıda anlatılıyor)

## 1. Kaggle hesabınızı telefonla doğrulayın

Kaggle, notebook'ların internete çıkabilmesi için telefon doğrulaması istiyor. Doğrulanmamış hesaplarda notebook'un **Internet** ayarı hiç görünmez. Eğitimdeki notebook'lar veritabanına internet üzerinden bağlandığı için bu adım zorunlu.

1. kaggle.com'da sağ üstteki profil resminize tıklayın ve **Settings** sayfasını açın.
2. **Phone Verification** bölümünde telefon numaranızı girin ve gelen kodu yazın.

Notebook'un sağ panelinde Internet satırının yanında **Get phone verified** bağlantısı görürseniz aynı doğrulamayı oradan da yapabilirsiniz.

## 2. FreeSQL hesabı açın ve bağlantı bilgilerinizi alın

FreeSQL, Oracle'ın ücretsiz sunduğu bir veritabanı hizmeti. Her hesaba kişisel bir şema veriliyor; eğitimdeki tablolar sizin şemanızda oluşturulacak.

1. **freesql.com** adresine gidin ve Oracle hesabınızla oturum açın. Hesabınız yoksa aynı sayfadan ücretsiz oluşturabilirsiniz.
2. Sayfadaki **Connect** düğmesine tıklayın. Açılan panelde bağlantı bilgileriniz görünür.
3. **Regenerate** ile bir şifre oluşturun.
4. İki bilgiyi güvenli bir yere (örneğin parola yöneticinize) kaydedin:
    - **Kullanıcı adı:** `ADINIZ_SCHEMA_XXXXX` biçimindedir; e-posta adresiniz değildir.
    - **Şifre:** az önce oluşturduğunuz şifre.
5. Paneldeki **servis adını** da not edin. Notebook varsayılan olarak `26ai_un3c1` kullanır; sizinki farklıysa 3. adımdaki sorun giderme bölümüne bakın.

> **Güvenlik:** Şifrenizi hiçbir notebook hücresine, e-postaya ya da sohbet penceresine yazmayın. Notebook şifrenizi gizli bir kutuda sorar ve hiçbir yere kaydetmez.

## 3. Kurulum notebook'unu çalıştırın

1. Kurulum notebook'unu açın: [Kurulum: Oracle SQL'e Giriş Eğitimi](https://www.kaggle.com/code/emreakisdev/kurulum-oracle-sql-e-giri-e-itimi)
2. Sağ üstteki **Copy & Edit** düğmesine tıklayın. Böylece notebook'un size ait bir kopyası açılır.
3. Sağ panelde **Session options** bölümünü açın ve **Internet** ayarını açık konuma getirin.
4. Üst menüden **Run → Run all** ile bütün hücreleri çalıştırın.
5. Notebook sizden önce **FreeSQL kullanıcı adınızı**, sonra **şifrenizi** ister. Hücrenin altındaki kutulara yazıp Enter'a basın.
6. Kurulum birkaç dakika sürer: tablolar oluşturulur, örnek veriler yüklenir ve kontrol edilir.
7. En sonda **🎉 Hazırsınız!** mesajını görmelisiniz.

**Bu mesajın ve üstündeki tablo sayılarının ekran görüntüsünü** **akis@backendguru.com** adresine gönderin. Ekran görüntüsünde şifrenizin görünmediğinden emin olun.

## Sorun giderme

| Ne görüyorsunuz? | Ne yapmalı? |
|---|---|
| Sağ panelde **Internet** ayarı yok | Kaggle hesabınız telefonla doğrulanmamış. 1. adımı yapın, sonra notebook sayfasını yenileyin. |
| `DPY-6005` ya da bağlantı zaman aşımı | Internet ayarı kapalı. Sağ panelden açın ve **Run all** ile yeniden çalıştırın. |
| `ORA-01017` (kullanıcı adı veya şifre hatalı) | Kullanıcı adının `…_SCHEMA_…` biçiminde olduğunu kontrol edin. Olmazsa FreeSQL'de **Connect → Regenerate** ile yeni şifre alıp tekrar deneyin. |
| `DPY-6001` ya da `ORA-12514` (servis adı bulunamadı) | FreeSQL Connect panelindeki servis adını kontrol edin. Farklıysa bağlantı hücresini şöyle değiştirip çalıştırın: `ch.connect(dsn="tcps://db.freesql.com:2484/SERVİS_ADINIZ")` |
| Notebook uzun süre işlem yapmadıysa hücreler çalışmıyor | Kaggle oturumu kapanmış olabilir. **Run all** ile baştan çalıştırın; kullanıcı adı ve şifre yeniden sorulur. |
| Başka bir hata | Hata mesajının altındaki 💡 ipucunu okuyun. Çözülmezse hata mesajının ekran görüntüsünü bize gönderin. |

## Eğitim günü

- Eğitimden 10 dakika önce bağlantıya katılın.
- Kaggle'da oturumunuzun açık olduğundan emin olun.
- Eğitimden önce eğitim notebook'unu açın: [Oracle SQL'e Giriş — Eğitim Notebook'u](https://www.kaggle.com/code/emreakisdev/oracle-sql-e-giri-e-itim-notebook-u). **Copy & Edit** ile kendi kopyanızı oluşturun ve sağ panelden **Internet** ayarını açın.
- FreeSQL kullanıcı adınız ve şifreniz yanınızda olsun.
- İkinci bir ekranınız varsa bir ekranda eğitim yayınını, diğerinde notebook'u açmanız işinizi kolaylaştırır.

Görüşmek üzere!
**Emre Akış** · backendguru.com
