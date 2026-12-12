# Oracle SQL'e Giriş — eğitim materyalleri

Bir günlük, uygulamalı Oracle SQL giriş eğitimi için notebook'lar, kurulum betikleri ve sentetik finans veri seti.

## Başlarken

Eğitimden önce [ön hazırlık rehberini](docs/ON_HAZIRLIK.md) izleyin (yaklaşık 20 dakika).

## İçerik

| Yol | Ne için |
| --- | --- |
| `notebooks/00_setup.ipynb` | Ön hazırlık: FreeSQL'e bağlanır ve eğitim verisini yükler |
| `notebooks/sql_intro_course.ipynb` | Eğitim günü: 8 modül, örnekler ve alıştırmalar |
| `course_helper.py` | Notebook'ların kullandığı yardımcı dosya |
| `setup/` | Tabloları oluşturan ve veriyi yükleyen SQL betikleri |
| `sql/` | Aynı SQL'ler; SQL Developer ya da FreeSQL worksheet için |
| `data/` | Aynı veri, CSV olarak |
| `diagrams/` | Şema ve animasyonlar |
| `docs/` | Ön hazırlık rehberi ve 3 sayfalık hızlı başvuru |

## Kaggle olmadan

FreeSQL worksheet'te önce `setup/01_create_tables.sql`, sonra `setup/02_load_data.sql` dosyasını **Run Script** ile çalıştırın.

## Veri seti

Bütün veriler sentetiktir: kişiler, IBAN'lar ve tutarlar uydurmadır. IBAN kontrol basamakları her zaman `00`'dır.

Şifrenizi hiçbir dosyaya ya da notebook hücresine yazmayın.

Emre Akış · backendguru.com
