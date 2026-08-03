#include "sim_config.hpp"

#include <cstdlib>
#include <string>

namespace mycpu::verify {

namespace {

constexpr uint64_t DEFAULT_PROGRESS_INTERVAL = 10000000ull;
constexpr size_t DEFAULT_HISTORY_SIZE = 200;

bool has_prefix(const std::string& arg, const char* prefix)
{
    return arg.rfind(prefix, 0) == 0;
}

uint64_t parse_u64(const std::string& value)
{
    return std::strtoull(value.c_str(), nullptr, 0);
}

}  // namespace

SimConfig parse_sim_config(int argc, char* const argv[])
{
    SimConfig config;

    for (int index = 1; index < argc; ++index) {
        const std::string arg = argv[index];

        if (arg == "+no_difftest") {
            config.no_difftest = true;
        } else if (arg == "+ecall_exit") {
            config.ecall_exit = true;
        } else if (has_prefix(arg, "+difftest_context=")) {
            const std::string value =
                arg.substr(std::string("+difftest_context=").size());
            config.difftest_context_count =
                static_cast<size_t>(parse_u64(value));
        } else if (has_prefix(arg, "+signature_reg=")) {
            const std::string value =
                arg.substr(std::string("+signature_reg=").size());
            config.signature_reg =
                static_cast<uint32_t>(parse_u64(value));
        } else if (has_prefix(arg, "+signature_pass=")) {
            const std::string value =
                arg.substr(std::string("+signature_pass=").size());
            config.signature_pass =
                static_cast<uint32_t>(parse_u64(value));
        } else if (arg == "+dataset_mode" || arg == "+v2_mode") {
            config.dataset_mode = true;
        } else if (arg == "+dataset_flat_mmio" ||
                   arg == "+v2_flat_mmio") {
            config.dataset_flat_mmio = true;
        } else if (arg == "+no_wave") {
            config.no_wave = true;
        } else if (arg == "+vcd" || arg == "+wave") {
            config.wave_requested = true;
        } else if (arg == "+trace") {
            config.detailed_commit_trace = true;
        } else if (arg == "+ignore_x31_fail") {
            config.ignore_x31_fail = true;
        } else if (has_prefix(arg, "+max_cycles=")) {
            const std::string value =
                arg.substr(std::string("+max_cycles=").size());
            config.max_cycles = parse_u64(value);
        } else if (has_prefix(arg, "+progress_interval=")) {
            const std::string value =
                arg.substr(std::string("+progress_interval=").size());
            config.progress_interval = parse_u64(value);
            if (config.progress_interval == 0) {
                config.progress_interval = DEFAULT_PROGRESS_INTERVAL;
            }
        } else if (has_prefix(arg, "+history_size=")) {
            const std::string value =
                arg.substr(std::string("+history_size=").size());
            config.history_size = static_cast<size_t>(parse_u64(value));
            if (config.history_size == 0) {
                config.history_size = DEFAULT_HISTORY_SIZE;
            }
        } else if (has_prefix(arg, "+hex_file=")) {
            config.hex_file_path =
                arg.substr(std::string("+hex_file=").size());
        } else if (has_prefix(arg, "+dram_file=")) {
            config.dram_file_path =
                arg.substr(std::string("+dram_file=").size());
        } else if (has_prefix(arg, "+vcd_dir=")) {
            config.vcd_dir =
                arg.substr(std::string("+vcd_dir=").size());
        } else if (!arg.empty() && arg[0] != '+' &&
                   config.elf_file_path.empty()) {
            config.elf_file_path = arg;
        }
    }

    return config;
}

}  // namespace mycpu::verify
