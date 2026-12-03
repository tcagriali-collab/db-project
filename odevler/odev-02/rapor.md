# Ödev Raporu

**Ödev no:** Ödev 2     **Hafta:** 6-7     **Tarih:** 04 / 12 / 2026

**Ad Soyad:** Çağrı Ali Turhan  **Öğrenci No:** 202507131014

**Program:** ☒ Yapay Zeka Operatörlüğü  ☐ Robotik ve Yapay Zeka

**Kullandığım veritabanı:** ☐ `llm_ops`  ☒ `robot_fleet`

**PR bağlantısı:** https://github.com/tcagriali-collab/db-project/pull/2

---

## 1. Fan-out

4. soruda toplam batarya, `robots` ile `missions` birleştirilince **262'den 700'e** çıktı. JOIN, her görev için robotun satırını bir kez daha yazıyor; bu yüzden robotun bataryası görev sayısı kadar toplandı. Atlas-01 (82), Kartal-01 (18) ve Kartal-03 (91) **3'er kez**, Mars-01 (47) ve Mars-02 (9) **2'şer kez**, Atlas-02 (15) bir kez sayıldı. Fark olan 438'in tamamı tekrar sayımdan geliyor. Doğru toplamı, JOIN yerine `WHERE id IN (SELECT robot_id FROM missions)` ile her robotu bir kez sayarak buldum.

Gerçek bir raporda bu hata filoyu olduğundan çok daha dolu gösterirdi: 6 robotun ortalaması 43.7 yerine 700 / 14 = 50 çıkardı. En çok görev alan robotlar en çok ağırlık kazandığı için, filo sorumlusu şarj ihtiyacını hafife alıp robotları şarja geç gönderebilirdi. Aynı hata maliyet ya da süre toplamlarında olsa bütçe şişkin raporlanırdı.

## 2. En zor karar

En çok `responses` tablosunu ayrı tutup tutmamayı düşündüm. Veride her sorunun tam bir yanıtı var (23.843'e 23.843), yani ilişki 1-1. İki seçenek vardı: yanıt sütunlarını (`source_chunk_count`, `generation_ms`, `is_empty`, `top_similarity`) `questions`'a eklemek ya da ayrı tabloda tutmak. Birleştirmek JOIN'den kurtarırdı ve şu anki veride hiçbir tekrar yaratmazdı.

Ayrı tutmayı seçtim, çünkü bu iki tablo farklı şeyleri anlatıyor: `questions` KCC'den gelen ve değişmeyen ham kayıt, `responses` ise benim RAG adımımın ölçümü. Getirme ayarlarını değiştirip adımı yeniden çalıştırdığımda soruya dokunmadan yalnızca yanıtları yenileyebilirim. Dönem sonunda aynı soruyu farklı ayarlarla çalıştırırsam ilişki 1-N'ye döner; o zaman `UNIQUE (question_id)` kısıtını kaldırıp bir `run_id` eklemem yeterli olacak. Şu anki 1-1'i ise `UNIQUE` kısıtıyla koruyorum.

## YZ kullanım beyanı

| Bölüm | Araç | Ne sordum (özet) | Cevabı nasıl doğruladım |
|---|---|---|---|
| Bölüm 1 (5 sorgu) | Claude (Claude Code) | Sorguları ve yorumları yazmasını istedim | Hepsini kendi `robot_fleet` veritabanımda çalıştırdım; satır sayıları (9, 10, 4, 700/262, 10) yorumlarla aynı. Fan-out'u `missions` tablosundaki görev sayılarını elle sayarak kontrol ettim |
| Bölüm 2 (ERD, normalizasyon, JOIN soruları) | Claude | Vize repomdaki temiz CSV'leri inceleyip ERD, normalizasyon notu ve JOIN sorularını yazmasını istedim | Kararların dayandığı sayımları CSV'lerden kontrol ettim: 48 ham yazım → 47 konu, 23.843 soru ↔ 23.843 yanıt, sorusuz 17 gün, ürün başına en çok 4 sektör |
| Rapor | Claude | Her iki soru için taslak | Sayıları sorgu çıktılarıyla karşılaştırdım; "en zor karar" bölümünü kendi tercihim olarak okuyup onayladım |

**İmza:** ________________________

*Doğruluk beyanı: Kullandığım tüm yardımcı kaynakları ve yapay zeka araçlarını yukarıda beyan ettim.*
