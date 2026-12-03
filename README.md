# db-project

**Kura #37 · Tarım × RAG bilgi asistanı × Anomali tespiti**
Çağrı Ali Turhan · 202507131014 · Veritabanı Yönetim Sistemleri (PostgreSQL), Güz 2026

Veri: Kisan Call Centre (KCC) çiftçi soruları, Nashik (Hindistan), 2018, 23.843 soru + Open-Meteo günlük hava (365 gün).
Vize çalışması: [vize-202507131014](https://github.com/tcagriali-collab/vize-202507131014)

Ana soru: Soru trafiğinde normal dışı artışlar hangi konuda ve hangi hafta yoğunlaşıyor? Bu artışlar mevsimsel hava değişiklikleriyle uyuşuyor mu?

---

## Veri Modeli

Vizede üç tabloyu (`questions`, `responses`, `weather_daily`) yalnızca CSV yükleyebilmek için anahtarsız kurmuştum. Burada anahtarları, ilişkileri ve tekrar eden metin sütunlarını düzelttim. Kararları temizlenmiş CSV'ler üzerinde yaptığım sayımlara dayandırdım.

### Güncel ERD

```mermaid
erDiagram
    topics ||--o{ topic_spellings : "ham yazımları"
    topic_spellings |o--o{ questions : "konusu"
    crops |o--o{ questions : "ürünü"
    weather_daily ||--o{ questions : "soru günü"
    questions ||--|| responses : "RAG yanıtı"

    topics {
        integer topic_id PK
        text name "UNIQUE, temiz ad"
    }
    topic_spellings {
        text raw_name PK "KCC'deki ham yazım"
        integer topic_id FK
    }
    crops {
        integer crop_id PK
        text name "UNIQUE"
    }
    weather_daily {
        date date PK
        numeric avg_temp_c
        numeric precipitation_mm
    }
    questions {
        integer question_id PK
        integer source_row "ham dosyadaki satır"
        date asked_at FK "weather_daily.date"
        text topic_raw FK "topic_spellings.raw_name, NULL olabilir"
        integer crop_id FK "NULL olabilir"
        text sector "agriculture, horticulture, ..."
        text query_text
        text answer_text
    }
    responses {
        integer response_id PK
        integer question_id FK "UNIQUE"
        integer source_chunk_count
        numeric generation_ms
        boolean is_empty
        numeric top_similarity
    }
```

**İlişkiler:**

- **topics → topic_spellings (1-N, zorunlu):** Bir konu en az bir, en çok birden fazla ham yazıma sahiptir; bir ham yazım tam olarak bir konuya aittir (48 ham yazım 47 konuya iniyor).
- **topic_spellings → questions (1-N, isteğe bağlı):** Bir ham yazım sıfır veya çok soruda geçer; bir soru en çok bir ham yazıma sahiptir, 1.151 soruda konu boş olduğu için hiç olmayabilir. Soru, temiz konuya bu yazım üzerinden bağlanıyor.
- **crops → questions (1-N, isteğe bağlı):** Bir ürün sıfır veya çok soruda geçer; bir soru en çok bir ürüne aittir, 905 soruda ürün boş.
- **weather_daily → questions (1-N):** Bir gün sıfır veya çok soru alır (17 günde hiç soru yok); bir soru tam olarak bir güne aittir, her soru tarihinin hava kaydı var.
- **questions → responses (1-1, zorunlu):** Bir soru tam olarak bir RAG yanıtına sahiptir; bir yanıt tam olarak bir soruya aittir (23.843 soru, 23.843 yanıt). `responses.question_id` üzerinde `UNIQUE` kısıtı bu 1-1'i korur.

### Normalizasyon notu

| Tablo | Karar ve gerekçe | Form |
|---|---|---|
| `questions` | Her satır tek soru, her hücre tek değer; `crop` sütununda virgüllü çoklu değer yok (0 satır). Vizedeki `channel` sütunu tüm satırlarda `phone`, bilgi taşımadığı için kaldırıldı. `question_length`, `query_text`'ten hesaplanabildiği için saklanmadı. | 1NF |
| `responses` | Anahtar tek sütun (`response_id`), bu yüzden kısmi bağımlılık olamaz. İleride aynı soru farklı RAG ayarlarıyla yeniden çalıştırılırsa anahtar `(question_id, run_id)` olur; o zaman yalnızca `run_id`'ye bağlı ayarlar (`top_k`, model) bu tabloda tutulmamalı, ayrı bir `rag_runs` tablosuna çıkmalı. Şu an ayarlar `rag_ayarlari.json`'da tek bir çalıştırma için sabit. | 2NF |
| `topics` + `topic_spellings` | Vizede `questions` hem `topic_raw` hem `topic` tutuyordu. `topic_raw → topic` (her ham yazım tek bir temiz konu belirliyor), yani `question_id → topic_raw → topic` geçişli bağımlılığı vardı: bir yazımın konusunu değiştirmek 12.402 satırı güncellemek demekti. Eşleme `topic_spellings`'e, temiz ad `topics`'e taşındı. | 3NF |
| `crops` | 161 farklı ürün adı tekrar ediyordu; ayrı tabloya alındı, yazım hatası tek yerde düzelir. | 3NF |
| `sector` (ayrılmadı) | `crop → sector` diye bir bağımlılık yok: bir ürün 4 farklı sektörle geçebiliyor. Sektör ürünün değil sorunun özelliği, `questions`'ta kaldı. | 3NF |
| `weather_daily` | Doğal anahtar `date`; sıcaklık ve yağış yalnızca güne bağlı. Ayrılacak bir şey yok. | 3NF |

### İki JOIN sorusu

**1. Konu bazında haftalık soru sayısı ve o haftanın ortalama yağışı (INNER JOIN)**
"Her konu için her hafta kaç soru geldi ve o hafta ortalama kaç mm yağış düştü?"
- `questions q JOIN topic_spellings s ON q.topic_raw = s.raw_name JOIN topics t ON s.topic_id = t.topic_id JOIN weather_daily w ON q.asked_at = w.date`
- **INNER JOIN**, çünkü anomali analizi konusu ve günü bilinen sorular üzerinden yapılıyor; konusu boş 1.151 soru bu soruda zaten anlamsız. Gruplama `date_trunc('week', q.asked_at), t.name`.

**2. Hiç soru gelmeyen günler (LEFT JOIN, eşleşmeyenler)**
"Hangi günlerde hiç soru gelmedi ve o günlerin havası nasıldı?"
- `weather_daily w LEFT JOIN questions q ON w.date = q.asked_at WHERE q.question_id IS NULL`
- **LEFT JOIN**, çünkü aranan şey sorusu olmayan günler; INNER JOIN onları sonuçtan atardı. Beklenen sonuç 17 gün. Bu boş günler haftalık ortalamaları düşürüyor; anomali eşiğini hesaplarken bunu bilmem gerekiyor.
