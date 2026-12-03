# Ödev Raporu

**Ödev no:** Ödev 2     **Hafta:** 6-7     **Tarih:** ____ / ____ / 2026

**Ad Soyad:** Çağrı Ali Turhan  **Öğrenci No:** 202507131014

**Program:** ☒ Yapay Zeka Operatörlüğü  ☐ Robotik ve Yapay Zeka

**Kullandığım veritabanı:** ☐ `llm_ops`  ☒ `robot_fleet`

**PR bağlantısı:** https://github.com/tcagriali-collab/db-project/pull/____

---

## 1. Fan-out

4. soruda toplam batarya, `robots` ile `missions` birleştirilince **262'den 700'e** çıktı. JOIN, her görev için robotun satırını bir kez daha yazıyor; bu yüzden robotun bataryası görev sayısı kadar toplandı. Atlas-01 (82), Kartal-01 (18) ve Kartal-03 (91) **3'er kez**, Mars-01 (47) ve Mars-02 (9) **2'şer kez**, Atlas-02 (15) bir kez sayıldı. Fark olan 438'in tamamı tekrar sayımdan geliyor. Doğru toplamı, JOIN yerine `WHERE id IN (SELECT robot_id FROM missions)` ile her robotu bir kez sayarak buldum.

Gerçek bir raporda bu hata filoyu olduğundan çok daha dolu gösterirdi: 6 robotun ortalaması 43.7 yerine 700 / 14 = 50 çıkardı. En çok görev alan robotlar en çok ağırlık kazandığı için, filo sorumlusu şarj ihtiyacını hafife alıp robotları şarja geç gönderebilirdi. Aynı hata maliyet ya da süre toplamlarında olsa bütçe şişkin raporlanırdı.

## 2. En zor karar

______ (proje bilgisi gelince eklenecek) ______

## YZ kullanım beyanı

| Bölüm | Araç | Ne sordum (özet) | Cevabı nasıl doğruladım |
|---|---|---|---|
| Bölüm 1 (5 sorgu) | Claude (Claude Code) | Sorguları ve yorumları yazmasını istedim | Hepsini kendi `robot_fleet` veritabanımda çalıştırdım; satır sayıları (9, 10, 4, 700/262, 10) yorumlarla aynı. Fan-out'u `missions` tablosundaki görev sayılarını elle sayarak kontrol ettim |
| Bölüm 2 (ERD, normalizasyon, JOIN soruları) | Claude | Kendi projemin tablolarını anlatıp ERD ve normalizasyon notunu yazmasını istedim | ERD'yi vizedeki ERD'mle karşılaştırdım, her ilişki cümlesini kendi senaryoma göre kontrol ettim |
| Rapor | Claude | Taslak | Sayıları sorgu çıktılarıyla karşılaştırdım |

**İmza:** ________________________

*Doğruluk beyanı: Kullandığım tüm yardımcı kaynakları ve yapay zeka araçlarını yukarıda beyan ettim.*
