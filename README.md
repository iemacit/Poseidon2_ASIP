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

## Ödev 3 – Python regresyon doğrulaması

Ödev 3 için `python/test_odev3_regression.py` deterministik ek regresyon testini çalıştırır:

```powershell
python .\\python\\test_odev3_regression.py
```

Test, sabit seed (`5232026`) ile 1.000 rastgele mesaj (her biri 1–16 alan elemanı) ve 11 uç durum olmak üzere toplam 1.011 vektör kullanır. Her vektörde digest'in tamsayı ve `[0, p)` aralığında olması ile aynı girdide tekrarlanabilirlik kontrol edilir. Sonuç `results/odev3_python_regression.json` dosyasına kaydedilir.

Bu test Python referans modeli regresyonudur. RTL testbench, gerçek RV64 çekirdek yürütmesi, FPGA ölçümü veya fiziksel performans sonucu değildir. RTL doğrulaması için Icarus Verilog; sentez için hedef ve constraint tanımlı Yosys/FPGA akışı ayrıca çalıştırılmalıdır.

### Ödev 3 – Tek komutla doğrulama

Proje kökünde aşağıdaki komut Python referans testlerini ve ortamda `vvp` varsa derlenmiş RTL testbench paketini çalıştırır; JSON ve metin özetini `results/` altına kaydeder:

```powershell
python .\python\run_odev3_validation.py
```

`vvp` kurulu değilse RTL bölümü `SKIP` olarak raporlanır; bu durum RTL testlerinin bu çalıştırmada yürütüldüğü anlamına gelmez. Python testleri referans model yazılım doğrulamasıdır. `results/odev3_validation_summary.json` ayrıntılı komutları, çıktıları, süreleri ve PASS/FAIL/SKIP durumlarını içerir.

## Ödev 3 – Ek RTL Doğrulama ve Mutation Testleri

30.12.2026 tarihinde WSL Ubuntu ortamında Icarus Verilog ile gerçekleştirilen ek doğrulama sonuçları:

| Test                              | Test Sayısı | Başarılı | Hatalı |
| --------------------------------- | ----------: | -------: | -----: |
| Fast Montgomery RTL rastgele test |      10.000 |   10.000 |      0 |
| Python referans regresyonu        |       1.011 |    1.011 |      0 |
| Mutation Test 1                   |         100 |        6 |     94 |
| Mutation Test 2                   |         100 |       11 |     89 |

Mutation testlerinde RTL tasarımına bilerek iki hata eklenmiştir. Her iki mutant da testler tarafından yakalanmıştır (2/2, %100). Mutasyonlar geçici dosyalar üzerinde gerçekleştirilmiş, orijinal RTL kaynak dosyası değiştirilmemiştir.

Fast Montgomery RTL testi 10.000 operand çiftiyle gerçekleştirilmiştir. Bu sonuç 10.000 tam Poseidon2 hash testi anlamına gelmez.

## Ödev 3 – Yosys Generic Sentez

Yosys 0.52 kullanılarak `poseidon2_rv64_decoder` top modülü üzerinde generic sentez gerçekleştirilmiştir.

| Ölçüm                          |   Sonuç |
| ------------------------------ | ------: |
| Hiyerarşik generic cell sayısı | 212.124 |
| DFFE hücreleri                 |  19.213 |
| DFF hücreleri                  |      18 |
| Toplam DFFE + DFF              |  19.231 |
| Bellek sayısı                  |       0 |
| Process sayısı                 |       0 |
| Yosys CHECK problemi           |       0 |

Bu sonuç genel sentez ve yapısal kontrol sonucudur. FPGA'ya özgü LUT/BRAM sayısı, fiziksel alan, maksimum çalışma frekansı, zamanlama kapanışı veya güç ölçümü değildir.

## Ek Doğrulama Raporları

`results/` dizinindeki ek kanıtlar:

- `odev3_final_validation.txt` – Final doğrulama özeti
- `odev3_final_validation.json` – Makine tarafından okunabilir doğrulama sonuçları
- `odev3_synthesis_summary.txt` – Yosys sentez özeti
- `odev3_synthesis_summary.json` – Sentez verileri
- `montgomery_fast_10000_rtl.log` – 10.000 RTL testinin simülasyon logu
- `mutation_test_1.log` ve `mutation_test_2.log` – Mutasyon test logları
- `yosys_rv64_synthesis.log` – Ayrıntılı Yosys sentez logu

## WSL Ubuntu Ortamında Çalıştırma

Proje dizininde Python testlerini çalıştırmak:

```bash
python3 python/test_field.py
python3 python/test_permutation.py
python3 python/test_sponge.py
python3 python/test_odev3_regression.py
```

Fast Montgomery RTL testbench derleme ve çalıştırma:

```bash
iverilog -g2012 -Wall -s tb_field_mul_montgomery_fast_random \
-o rtl/build/montgomery_fast_10000_fresh.vvp \
rtl/field_mul_montgomery_fast.v \
rtl/testbench/tb_field_mul_montgomery_fast_random.v

vvp rtl/build/montgomery_fast_10000_fresh.vvp
```

Not: RTL testbench vektör dosyası proje kökünden çalıştırılmalıdır. Yosys sentez raporu `results/yosys_rv64_synthesis.log` dosyasında bulunmaktadır.

## Ödev 3 – Derleyici Üretimi RV64 Komutlarının RTL Doğrulaması

`benchmarks/poseidon2_custom_loop.c` kaynak kodu,
`riscv-none-elf-gcc 15.2.0` derleyicisiyle
`-O2 -march=rv64im -mabi=lp64` seçenekleri kullanılarak derlenmiştir.
Oluşturulan RISC-V ELF nesne dosyası ve disassembly çıktısı incelenerek
özel komutların makine kodları doğrulanmıştır.

| Komut   | Makine kodu  |
| ------- | ------------ |
| P2LOAD  | `0x0106800B` |
| P2CFG   | `0x0005900B` |
| P2START | `0x0000200B` |
| P2WAIT  | `0x0000300B` |
| P2READ  | `0x0007C70B` |

Derleyicinin ürettiği komut kodları kullanılarak
`rtl/testbench/tb_poseidon2_rv64_compiler_codes.v` testbench'i
çalıştırılmıştır.

| Doğrulama            |    Sonuç |
| -------------------- | -------: |
| Toplam test          |       16 |
| Başarılı             |       16 |
| Hatalı               |        0 |
| Hash karşılaştırması | Başarılı |

Beklenen ve RTL tarafından üretilen hash değerleri aynıdır:

`19a4b62a3ec1c18d26e06c4ccb89cfd4cc36424b4c76f51cc7af393b41acca4e`

Bu test, derleyici tarafından üretilen özel komut kodlarının RTL decoder
ve hızlandırıcı arayüzü üzerinden doğrulanmasını kapsar. Testbench,
işlemci register dosyasını ve gerçek işlemci yürütmesini modellemez.
Dolayısıyla gerçek RV64 CPU entegrasyonu veya fiziksel işlemci üzerinde
çalıştırma sonucu olarak değerlendirilmemelidir.

İlgili raporlar:

- `results/rv64_custom_compile_verification.txt`
- `results/rv64_compiler_codes_verification.txt`
- `results/rv64_compiler_codes_test.log`
- `results/poseidon2_custom_loop_O2_disassembly.txt`

## WSL Kaynak Kodundan Yeniden Derleme ve Final Doğrulaması

Windows ortamında önceden derlenmiş Icarus Verilog `.vvp` dosyalarının WSL altında doğrudan çalıştırılması platform uyumsuzluğuna neden olabileceğinden, final doğrulama akışı kaynak RTL dosyalarını WSL ortamında yeniden derleyecek şekilde düzenlenmiştir.

Doğrulama ortamı:

- Ubuntu WSL
- Icarus Verilog 12.0
- Python 3.14.4
- `iverilog` ve `vvp` araçları `/usr/bin/` altında

Final doğrulama komutu:

```bash
python3 python/run_odev3_validation.py
```

Runner, beş Python referans testini ve üç RTL testbench'ini kaynak kodlarından yeniden derleyerek çalıştırır.

| Test                          |                        Sonuç |
| ----------------------------- | ---------------------------: |
| Python field                  |                         PASS |
| Python permutation            |                         PASS |
| Python sponge                 |                         PASS |
| Python regression             |                         PASS |
| Python hash regression         |              10.000/10.000 PASS |
| Field addition RTL            |                         PASS |
| Poseidon2 sponge RTL          |                 100/100 PASS |
| RV64 compiler instruction RTL |                   16/16 PASS |
| **Toplam runner sonucu**      | **8 PASS / 0 FAIL / 0 SKIP** |

Runner eski, önceden derlenmiş Windows `.vvp` dosyalarını kullanmaz. RTL testleri `rtl/build/wsl/` altında yeniden oluşturulur.

Makine tarafından okunabilir sonuçlar:

- `results/odev3_validation_summary.json`
- `results/odev3_validation_summary.txt`

WSL üzerinde yeniden derlenen RTL simülasyon logları:

- `results/field_add_wsl.log`
- `results/poseidon2_sponge_wsl.log`
- `results/rv64_compiler_codes_wsl.log`

Bu 8/8 sonucu, runner kapsamındaki beş Python testi ve üç RTL testbench'inin başarılı olduğunu gösterir. Bütün RTL birimlerinin 10.000'er vektörle test edildiği anlamına gelmez. Fast Montgomery RTL birimi 10.000 operand çiftiyle doğrulanmıştır. Ayrıca Python referans modelinde 10.000 Poseidon2 hash girdisi test edilmiş, 10.000/10.000 başarılı sonuç alınmış ve 20 tekrar üretilebilirlik kontrolü geçmiştir. Bu Python testi 10.000 RTL hash testi anlamına gelmez.

## Test Kapsamı ve Donanım Ölçümlerinin Sınırları

Proje kapsamında Python referans modeli, Verilog RTL modülleri, özel komut decoder yapısı ve hızlandırıcı arayüzü fonksiyonel olarak doğrulanmıştır.

Simülasyon sonuçları, tasarımın belirtilen test vektörleri ve test senaryoları altında beklenen sonuçları ürettiğini göstermektedir.

Bununla birlikte:

- Gerçek RV64 işlemci çekirdeği entegrasyonu gerçekleştirilmemiştir.
- CPU register dosyası ve gerçek işlemci komut yürütme hattı modellenmemiştir.
- FPGA üzerinde fiziksel uygulama gerçekleştirilmemiştir.
- FPGA LUT/BRAM kullanımı, maksimum çalışma frekansı, zamanlama kapanışı ve güç tüketimi ölçülmemiştir.
- Simülasyondaki clock cycle sonuçları fiziksel donanım performansı olarak yorumlanmamalıdır.

## Yapay Zekâ Kullanım Beyanı

Projenin geliştirilmesi ve raporlanması sürecinde yapay zekâ araçlarından teknik araştırma, kod geliştirme ve düzenleme desteği, test senaryolarının oluşturulması, hata ayıklama ve dokümantasyon hazırlama amacıyla yararlanılmıştır.

Yapay zekâ tarafından önerilen kod ve teknik açıklamalar doğrudan doğrulanmış sonuç olarak kabul edilmemiş; proje kapsamında Python referans modeli, RTL simülasyonları, testbench çıktıları ve sentez kontrolleri kullanılarak değerlendirilmiştir.

Tasarım kararları, testlerin çalıştırılması, sonuçların incelenmesi ve proje çıktılarının doğrulanması kullanıcı tarafından gerçekleştirilmiştir.
