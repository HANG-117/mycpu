#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>

namespace mycpu::verify {

// Command-line configuration owned by the C++ simulation harness.
//
// The RTL still receives the original argv through Verilated::commandArgs().
// Parsing this structure must therefore never consume, remove, or rewrite a
// plusarg that is also observed by SystemVerilog.
struct SimConfig {
    std::string elf_file_path;
    std::string hex_file_path;
    std::string dram_file_path;
    std::string vcd_dir = "tests/vcd";

    uint64_t max_cycles = 10000000ull;
    uint64_t progress_interval = 10000000ull;
    size_t history_size = 200;
    size_t difftest_context_count = 0;
    std::optional<uint32_t> signature_reg;
    std::optional<uint32_t> signature_pass;

    bool no_difftest = false;
    bool ecall_exit = false;
    bool dataset_mode = false;
    // +v2_mode also enables the long-program dataset behavior, but remains
    // distinguishable so the official v2 image can use its exact finish PC.
    bool v2_mode = false;
    bool dataset_flat_mmio = false;
    bool no_wave = false;
    bool wave_requested = false;
    bool detailed_commit_trace = false;

    bool vcd_enabled() const
    {
        return wave_requested && !no_wave;
    }

    bool signature_exit_enabled() const
    {
        return signature_reg.has_value() && signature_pass.has_value();
    }
};

// Preserve the historical sim_main.cpp parsing rules:
// - the first non-plus argument is the ELF path;
// - unknown plusargs are ignored by C++ and remain visible to RTL;
// - +v2_mode enables dataset behavior and also selects strict v2 completion;
// - only +v2_flat_mmio enables the flat-MMIO state recorded by C++;
// - numeric conversion uses strtoull(base=0);
// - zero progress/history values fall back to their historical defaults.
// Signature exit is only enabled when both optional signature values exist.
SimConfig parse_sim_config(int argc, char* const argv[]);

}  // namespace mycpu::verify
