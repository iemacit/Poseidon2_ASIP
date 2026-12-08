# Poseidon2 ASIP – RV64 RISC-V Tabanlı Kriptografik Hızlandırıcı

## Proje Hakkında

Bu proje, BN254 sonlu alanı üzerinde çalışan Poseidon2 permütasyon ve Sponge yapısının RTL kullanılarak gerçekleştirilmesini ve RISC-V RV64 mimarisi için özel komut arayüzüyle kontrol edilmesini amaçlamaktadır.

Proje kapsamında Python referans modeli geliştirilmiş, Verilog RTL modülleri tasarlanmış ve Icarus Verilog ile fonksiyonel doğrulama testleri gerçekleştirilmiştir.

**Proje başlığı:** Poseidon2 Kriptografik Hash Algoritmasının RISC-V Tabanlı Özel Komutlarla Hızlandırılması

## Teknik Özellikler

| Özellik                | Değer          |
| ---------------------- | -------------- |
| Algoritma              | Poseidon2      |
| Sonlu alan             | BN254          |
| Durum genişliği        | 3              |
| S-box                  | x⁵             |
| Toplam tur             | 64             |
| Tam tur                | 8              |
| Kısmi tur              | 56             |
| Sponge rate            | 2              |
| Sponge capacity        | 1              |
| Hedef mimari           | RISC-V RV64    |
| Donanım tanımlama dili | Verilog        |
| Simülasyon aracı       | Icarus Verilog |
| Referans dili          | Python 3.11    |

## Proje Mimarisi

Proje üç ana bölümden oluşmaktadır:

### 1. Python Referans Modeli

`python/` dizininde sonlu alan işlemleri, S-box, Poseidon2 permütasyonu ve Sponge yapısı bulunmaktadır.

Python modeli RTL sonuçlarının doğrulanmasında referans olarak kullanılmıştır.

### 2. Verilog Donanım Tasarımı

`rtl/` dizininde aşağıdaki donanım modülleri bulunmaktadır:

- Sonlu alan toplama ve çıkarma modülleri
- Montgomery çarpma modülleri
- Radix-4 Montgomery çarpma optimizasyonu
- Poseidon2 S-box
- Tam ve kısmi tur birimleri
- İteratif Poseidon2 çekirdeği
- Poseidon2 Sponge çekirdeği
- Hash çekirdeği

### 3. RV64 Özel Komut Arayüzü

RV64 için CUSTOM_0 opcode tabanlı bir komut çözümleyici ve hızlandırıcı arayüzü geliştirilmiştir.

Desteklenen komutlar:

| Komut   | İşlev                         |
| ------- | ----------------------------- |
| P2LOAD  | Mesaj verisini yükler         |
| P2CFG   | Mesaj uzunluğunu yapılandırır |
| P2START | İşlemi başlatır               |
| P2WAIT  | İşlemin tamamlanmasını bekler |
| P2READ  | Hash sonucunu okur            |

Bu çalışma özel komut çözümleyicisi ve hızlandırıcı arayüzünün RTL düzeyinde doğrulanmasını kapsamaktadır. Gerçek bir RV64 işlemci çekirdeğine entegrasyon henüz gerçekleştirilmemiştir.

## Montgomery Çarpma Optimizasyonu

İlk Montgomery çarpma tasarımında işlem 256 clock cycle sürmektedir.

Radix-4 yaklaşımıyla geliştirilen hızlı tasarımda iki radix-2 iterasyonu bir clock cycle içerisinde gerçekleştirilerek çarpma süresi 128 cycle seviyesine indirilmiştir.

Poseidon2 iteratif çekirdeğinde elde edilen sonuçlar:

| Ölçüm                   |        Değer |
| ----------------------- | -----------: |
| İlk iteratif çekirdek   | 82.816 cycle |
| Hızlı iteratif çekirdek | 41.856 cycle |
| Kazanılan cycle         |       40.960 |
| Cycle azalması          |       %49,46 |
| Cycle tabanlı oran      |       1,978× |

Bu değerler Icarus Verilog simülasyonundaki clock cycle sayılarıdır. Gerçek donanım çalışma süresi veya frekans artışı olarak değerlendirilmemelidir.

## Doğrulama Sonuçları

Python testleri:

- Sonlu alan testleri başarılı.
- Poseidon2 permütasyon testleri başarılı.
- Sponge referans testleri başarılı (11/11).

RTL testleri:

- Montgomery çarpma testleri başarılı.
- Hızlı Montgomery çarpma testleri başarılı.
- S-box ve tur birimi testleri başarılı.
- Poseidon2 permütasyon testleri başarılı.
- Sponge RTL rastgele testleri başarılı (100/100).
- RV64 decoder ve hızlandırıcı rastgele testleri başarılı (100/100).

RTL testlerinde Python referans sonuçlarıyla karşılaştırma yapılmıştır.

## Klasör Yapısı

```text
Poseidon2_ASIP/
│
├── benchmarks/
│   └── benchmark.py
│
├── python/
│   ├── constants.py
│   ├── field.py
│   ├── montgomery.py
│   ├── permutation.py
│   ├── sponge.py
│   ├── sbox.py
│   └── test_*.py
│
├── rtl/
│   ├── field_*.v
│   ├── poseidon2_*.v
│   ├── testbench/
│   └── build/
│
├── results/
│   ├── environment.json
│   ├── python_baseline.json
│   ├── montgomery_rtl_baseline.json
│   ├── montgomery_fast_rtl_baseline.json
│   ├── sponge_rtl_results.json
│   ├── rv64_decoder_results.json
│   └── rv64_decoder_random_results.json
│
└── README.md
```

## Çalıştırma

Proje ana dizininde PowerShell üzerinden Python testleri:

```powershell
python .\python\test_field.py
python .\python\test_permutation.py
python .\python\test_sponge.py
```

RTL simülasyonları Icarus Verilog ile gerçekleştirilmiştir. Testbench kaynakları `rtl/testbench/`, derlenmiş simülasyon dosyaları `rtl/build/` dizinindedir.

Örnek:

```powershell
vvp .\rtl\build\poseidon2_sponge_test.vvp
vvp .\rtl\build\rv64_decoder_random_test.vvp
```

## Sınırlamalar ve Gelecek Çalışmalar

- Tasarım gerçek bir RV64 işlemci çekirdeğine henüz entegre edilmemiştir.
- FPGA üzerinde uygulama ve gerçek donanım ölçümleri yapılmamıştır.
- Sentez alanı, maksimum çalışma frekansı ve güç tüketimi ölçülmemiştir.
- Sponge padding yapısı bu proje kapsamında tanımlanmış özel bir yapıdır; standart uyumluluğu veya kriptografik güvenlik iddiası taşımaz.
- Gelecek çalışmalarda gerçek RISC-V işlemci entegrasyonu, FPGA sentezi ve donanım performans ölçümleri hedeflenmektedir.

## Geliştirme Ortamı

- Windows
- Python 3.11.1
- Icarus Verilog
- Intel Core i7-11600H @ 2.90 GHz
