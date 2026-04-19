#include <iostream>
#include <fstream>
#include <random>
#include <chrono>
#include <sys/mman.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <cstring>
#include <vector>
#include <thread>
#include <algorithm>
#include <getopt.h>
#include <filesystem>

struct Config {
    size_t file_size_gb = 1;
    size_t page_size = 4096;
    bool random_access = false;
    bool use_madvise = false;
    unsigned int num_threads = 1;
    int num_runs = 10;
    std::string filename = "test_data.bin";
};

void print_usage(const char* prog_name) {
    std::cout << "Usage: " << prog_name << " [options]\n"
              << "Options:\n"
              << "  -s, --size GB          Dateigröße in GB (default: 4)\n"
              << "  -p, --pagesize BYTES   Page-Größe in Bytes (default: 4096)\n"
              << "  -r, --random           Random statt sequenzieller Zugriff\n"
              << "  -m, --madvise          madvise Hinting aktivieren\n"
              << "  -t, --threads NUM      Anzahl Threads (default: 1)\n"
              << "  -n, --runs NUM         Anzahl Durchläufe (default: 1)\n"
              << "  -f, --file NAME        Dateiname (default: test_data.bin)\n"
              << "  -h, --help             Diese Hilfe anzeigen\n";
}

void create_random_file(const std::string& filename, size_t file_size) {
    std::cout << "Erstelle " << (file_size / (1024.0 * 1024 * 1024))
              << " GB Datei mit zufälligen Daten..." << std::endl;

    std::ofstream file(filename, std::ios::binary);
    if (!file) {
        std::cerr << "Fehler beim Erstellen der Datei!" << std::endl;
        exit(1);
    }

    std::random_device rd;
    std::mt19937 gen(rd());
    std::uniform_int_distribution<uint32_t> dist(0, UINT32_MAX);

    const size_t BUFFER_SIZE = 1024 * 1024; // 1 MB Buffer
    uint32_t* buffer = new uint32_t[BUFFER_SIZE / sizeof(uint32_t)];

    size_t bytes_written = 0;
    while (bytes_written < file_size) {
        size_t to_write = std::min(BUFFER_SIZE, file_size - bytes_written);

        for (size_t i = 0; i < to_write / sizeof(uint32_t); ++i) {
            buffer[i] = dist(gen);
        }

        file.write(reinterpret_cast<char*>(buffer), to_write);
        bytes_written += to_write;

        if (bytes_written % (256 * 1024 * 1024) == 0) {
            std::cout << "  " << (bytes_written / (1024 * 1024)) << " MB geschrieben..." << std::endl;
        }
    }

    delete[] buffer;
    file.close();
    std::cout << "Datei erfolgreich erstellt!" << std::endl;
}

void process_pages(uint8_t* data, const std::vector<size_t>& page_indices, size_t page_size, int thread_id) {
    const size_t STANDARD_PAGE_SIZE = 4096;
    const size_t CACHE_LINE_SIZE = 64;
    const size_t num_subpages = page_size / STANDARD_PAGE_SIZE;

    // Einmal Zufallswert generieren
    std::random_device rd;
    uint64_t write_value = rd() | ((uint64_t)thread_id << 32);

    auto t_start = std::chrono::steady_clock::now();

    for (size_t i = 0; i < page_indices.size(); ++i) {
        size_t page = page_indices[i];
        size_t offset = page * page_size;

        if (num_subpages == 1) {
            // Standard 4 KB: Nur erste 8 Cache Lines
            uint64_t* page_data = reinterpret_cast<uint64_t *>(data + offset);
            const size_t num_uint64_per_cacheline = CACHE_LINE_SIZE / sizeof(uint64_t);  // 8

            for (size_t cl = 0; cl < 8; ++cl) {
                page_data[cl * num_uint64_per_cacheline] = write_value;
            }
        } else {
            // Größere Pages: Erste 8 Cache Lines jeder Subpage, interleaved
            const size_t num_uint64_per_cacheline = CACHE_LINE_SIZE / sizeof(uint64_t);

            for (size_t cl = 0; cl < 8; ++cl) {
                for (size_t subpage = 0; subpage < num_subpages; ++subpage) {
                    size_t subpage_offset = offset + (subpage * STANDARD_PAGE_SIZE);
                    uint64_t* subpage_data = reinterpret_cast<uint64_t *>(data + subpage_offset);
                    subpage_data[cl * num_uint64_per_cacheline] = write_value;
                }
            }
        }
    }

    auto t_end = std::chrono::steady_clock::now();
    auto s = std::chrono::duration_cast<std::chrono::milliseconds>(t_end - t_start).count();
    printf("thread %d runtime: %ld ms\n", thread_id, s);
}

int main(int argc, char* argv[]) {
    Config config;

    // Command-line Argumente parsen
    static struct option long_options[] = {
        {"size",     required_argument, 0, 's'},
        {"pagesize", required_argument, 0, 'p'},
        {"random",   no_argument,       0, 'r'},
        {"madvise",  no_argument,       0, 'm'},
        {"threads",  required_argument, 0, 't'},
        {"runs",     required_argument, 0, 'n'},
        {"file",     required_argument, 0, 'f'},
        {"help",     no_argument,       0, 'h'},
        {0, 0, 0, 0}
    };

    int opt;
    int option_index = 0;
    while ((opt = getopt_long(argc, argv, "s:p:rmt:n:f:h", long_options, &option_index)) != -1) {
        switch (opt) {
            case 's':
                config.file_size_gb = std::stoull(optarg);
                break;
            case 'p':
                config.page_size = std::stoull(optarg);
                break;
            case 'r':
                config.random_access = true;
                break;
            case 'm':
                config.use_madvise = true;
                break;
            case 't':
                config.num_threads = std::stoi(optarg);
                break;
            case 'n':
                config.num_runs = std::stoi(optarg);
                break;
            case 'f':
                config.filename = optarg;
                break;
            case 'h':
                print_usage(argv[0]);
                return 0;
            default:
                print_usage(argv[0]);
                return 1;
        }
    }

    const size_t FILE_SIZE = config.file_size_gb * 1024ULL * 1024 * 1024;
    const size_t NUM_PAGES = FILE_SIZE / config.page_size;

    // Konfiguration ausgeben
    std::cout << "\n=== KONFIGURATION ===" << std::endl;
    std::cout << "Dateigröße: " << config.file_size_gb << " GB" << std::endl;
    std::cout << "Page-Größe: " << config.page_size << " Bytes" << std::endl;
    std::cout << "Anzahl Pages: " << NUM_PAGES << std::endl;
    std::cout << "Zugriffsmuster: " << (config.random_access ? "Random" : "Sequenziell") << std::endl;
    std::cout << "madvise Hinting: " << (config.use_madvise ? "Aktiviert" : "Deaktiviert") << std::endl;
    std::cout << "Anzahl Threads: " << config.num_threads << std::endl;
    std::cout << "Anzahl Durchläufe: " << config.num_runs << std::endl;
    std::cout << "Dateiname: " << config.filename << std::endl;
    std::cout << "=====================\n" << std::endl;

    // Datei immer neu erstellen
    create_random_file(config.filename, FILE_SIZE);

    std::cout << "\nÖffne Datei mit mmap..." << std::endl;

    // Datei mit mmap öffnen
    int fd = open(config.filename.c_str(), O_RDWR);
    if (fd == -1) {
        std::cerr << "Fehler beim Öffnen der Datei!" << std::endl;
        return 1;
    }

    void* mapped = mmap(nullptr, FILE_SIZE, PROT_READ | PROT_WRITE,
                        MAP_PRIVATE | MAP_POPULATE, fd, 0);

    if (mapped == MAP_FAILED) {
        std::cerr << "mmap fehlgeschlagen!" << std::endl;
        close(fd);
        return 1;
    }

    uint8_t* data = static_cast<uint8_t*>(mapped);

    // madvise Hinting anwenden
    if (config.use_madvise) {
        std::cout << "Wende madvise Hinting an..." << std::endl;
        if (config.random_access) {
            madvise(mapped, FILE_SIZE, MADV_RANDOM);
        } else {
            madvise(mapped, FILE_SIZE, MADV_SEQUENTIAL);
        }
    }

    std::cout << "mmap erfolgreich!" << std::endl;

    // Page-Indizes vorbereiten
    std::vector<size_t> page_indices(NUM_PAGES);
    for (size_t i = 0; i < NUM_PAGES; ++i) {
        page_indices[i] = i;
    }

    // Mehrere Durchläufe
    for (int run = 0; run < config.num_runs; ++run) {
        std::cout << "\n=== DURCHLAUF " << (run + 1) << " / " << config.num_runs << " ===" << std::endl;

        if (config.random_access) {
            std::cout << "Shuffling Page-Indizes für Random Access..." << std::endl;
            std::random_device rd;
            std::mt19937 g(rd());
            std::shuffle(page_indices.begin(), page_indices.end(), g);
        }

        // Pages auf Threads aufteilen
        std::vector<std::vector<size_t>> thread_pages(config.num_threads);
        for (size_t i = 0; i < page_indices.size(); ++i) {
            int target_thread = i % config.num_threads;
            thread_pages[target_thread].push_back(page_indices[i]);
        }

        std::cout << "Pages auf Threads verteilt:" << std::endl;
        for (int i = 0; i < config.num_threads; ++i) {
            std::cout << "  Thread " << i << ": " << thread_pages[i].size() << " Pages" << std::endl;
        }

        auto start = std::chrono::steady_clock::now();

        // Threads starten
        std::vector<std::thread> threads;
        for (int i = 0; i < config.num_threads; ++i) {
            threads.emplace_back(process_pages, data, std::ref(thread_pages[i]),
                               config.page_size, i);
        }

        // Auf alle Threads warten
        for (auto& t : threads) {
            t.join();
        }

        auto end_processing = std::chrono::steady_clock::now();

        auto processing_duration = std::chrono::duration_cast<std::chrono::milliseconds>(end_processing - start);
        double processing_seconds = processing_duration.count() / 1000.0;
        std::cout << "Page-Bearbeitung: " << processing_seconds << " Sekunden (" << processing_duration.count() << " ms)" << std::endl;
    }
    std::cout << std::endl;

    // msync separat messen
    auto start_msync = std::chrono::steady_clock::now();
    msync(mapped, FILE_SIZE, MS_SYNC);
    auto end_msync = std::chrono::steady_clock::now();
    auto msync_duration = std::chrono::duration_cast<std::chrono::nanoseconds>(end_msync - start_msync); // std::chrono::duration_cast<std::chrono::milliseconds>
    double msync_seconds = msync_duration.count() / 1000.0;
    std::cout << "msync: " << msync_seconds << " Mikrosekunden (" << msync_duration.count() << " ns)" << std::endl;

    std::cout << "Benchmark abgeschlossen! Räume auf..." << std::endl;

    // Aufräumen
    munmap(mapped, FILE_SIZE);
    close(fd);
    if (!std::filesystem::remove(config.filename)) {
        std::cout << "Datei konnte nicht gelöscht werden\n";
    }

    std::cout << "\nBenchmark abgeschlossen!" << std::endl;

    return 0;
}