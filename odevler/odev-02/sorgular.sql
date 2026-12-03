-- Ödev 2, Bölüm 1: Filo soruları
-- Ad Soyad: Çağrı Ali Turhan
-- Veritabanı: robot_fleet
-- Her sorgunun altına sonucu açıklayan tek cümlelik yorum yaz.

-- Soru 1: Her robotun adı, operatör adı ve operatör telefonu (INNER JOIN)
SELECT r.name AS robot,
       o.operator_name,
       o.phone
FROM robots AS r
INNER JOIN operators AS o
        ON r.operator_name = o.operator_name
ORDER BY r.id;
-- Yorum: 9 satır döndü; 10 robottan Mars-03'ün operatörü NULL olduğu için eşleşecek operatör bulunamadı ve INNER JOIN onu sonuçtan çıkardı.


-- Soru 2: Aynı liste, bütün robotlar görünsün (LEFT JOIN). 1. sorguyla karşılaştır, kim kayboldu?
SELECT r.name AS robot,
       o.operator_name,
       o.phone
FROM robots AS r
LEFT JOIN operators AS o
       ON r.operator_name = o.operator_name
ORDER BY r.id;
-- Yorum: 10 satır döndü; 1. sorguda kaybolan Mars-03 geri geldi, operatör adı ve telefonu NULL görünüyor çünkü henüz bir operatöre atanmadı.


-- Soru 3: Hiç görev almamış robotların adı ve modeli
SELECT r.name,
       r.model
FROM robots AS r
LEFT JOIN missions AS m
       ON r.id = m.robot_id
WHERE m.id IS NULL
ORDER BY r.id;
-- Yorum: 4 satır döndü (Kartal-02, Atlas-03, Mars-03, Kartal-04); bu robotların missions tablosunda hiç kaydı olmadığı için LEFT JOIN m.id'yi NULL bıraktı.


-- Soru 4a: JOIN ile hesaplanan toplam batarya (görevi olan robotlar)
SELECT sum(r.battery_level) AS toplam_batarya_join
FROM robots AS r
INNER JOIN missions AS m
        ON r.id = m.robot_id;
-- 700

-- Soru 4b: JOIN kullanmadan doğru toplam
SELECT sum(r.battery_level) AS toplam_batarya_dogru
FROM robots AS r
WHERE r.id IN (SELECT m.robot_id
               FROM missions AS m);
-- 262

-- Yorum (iki sonuç ve fark): JOIN 700, doğru toplam 262; JOIN her görev için robotun satırını tekrarladığından 3 görevli Atlas-01, Kartal-01 ve Kartal-03 üçer, Mars-01 ve Mars-02 ikişer kez sayıldı (fan-out), yani fark 438 tamamen tekrar sayımdan geliyor.


-- Soru 5: Robot başına görev sayısı; count(*) ve count(m.id) yan yana
SELECT r.name,
       count(*)    AS count_yildiz,
       count(m.id) AS gorev_sayisi
FROM robots AS r
LEFT JOIN missions AS m
       ON r.id = m.robot_id
GROUP BY r.id, r.name
ORDER BY r.id;
-- Yorum (hangi robotlarda ikisi farklı?): 10 satır döndü; görevi olmayan Kartal-02, Atlas-03, Mars-03 ve Kartal-04'te count(*) 1, count(m.id) 0 çıktı, çünkü count(*) LEFT JOIN'in eklediği boş satırı da sayıyor, count(m.id) ise NULL'u saymıyor.
