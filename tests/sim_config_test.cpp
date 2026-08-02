#include <cstdlib>
#include <initializer_list>
#include <iostream>
#include <string>
#include <vector>

#include "sim_config.hpp"
#include "signature_check.hpp"

using mycpu::verify::SimConfig;
using mycpu::verify::SignatureStatus;
using mycpu::verify::check_signature_write;
using mycpu::verify::parse_sim_config;

namespace {

[[noreturn]] void fail(const std::string& message)
{
    std::cerr << "[FAIL] sim config: " << message << "\n";
    std::exit(1);
}

void expect(bool condition, const std::string& message)
{
    if (!condition) {
        fail(message);
    }
}

SimConfig parse(std::initializer_list<const char*> arguments)
{
    std::vector<std::string> storage;
    storage.reserve(arguments.size());
    for (const char* argument : arguments) {
        storage.emplace_back(argument);
    }

    std::vector<char*> argv;
    argv.reserve(storage.size());
    for (std::string& argument : storage) {
        argv.push_back(argument.data());
    }

    return parse_sim_config(static_cast<int>(argv.size()), argv.data());
}

void test_defaults()
{
    const SimConfig config = parse({"sim"});

    expect(config.elf_file_path.empty(), "default ELF path");
    expect(config.hex_file_path.empty(), "default IROM path");
    expect(config.dram_file_path.empty(), "default DRAM path");
    expect(config.vcd_dir == "tests/vcd", "default VCD directory");
    expect(config.max_cycles == 10000000ull, "default max cycles");
    expect(config.progress_interval == 10000000ull,
           "default progress interval");
    expect(config.history_size == 200, "default history size");
    expect(config.difftest_context_count == 0,
           "default difftest context");
    expect(!config.signature_reg.has_value(), "default signature register");
    expect(!config.signature_pass.has_value(), "default signature pass value");
    expect(!config.signature_exit_enabled(),
           "signature exit disabled by default");
    expect(!config.no_difftest, "difftest enabled by default");
    expect(!config.ecall_exit, "ECALL exit disabled by default");
    expect(!config.dataset_mode, "dataset mode disabled by default");
    expect(!config.dataset_flat_mmio,
           "dataset flat MMIO disabled by default");
    expect(!config.wave_requested, "wave not requested by default");
    expect(!config.no_wave, "no-wave override absent by default");
    expect(!config.vcd_enabled(), "VCD disabled by default");
    expect(!config.detailed_commit_trace,
           "detailed commit trace disabled by default");
}

void test_complete_argument_set()
{
    const SimConfig config = parse({
        "sim",
        "+no_difftest",
        "+ecall_exit",
        "+difftest_context=0x20",
        "+signature_reg=0x1f",
        "+signature_pass=077",
        "+dataset_mode",
        "+dataset_flat_mmio",
        "+wave",
        "+trace",
        "+max_cycles=0x123",
        "+progress_interval=077",
        "+history_size=0x40",
        "+hex_file=irom.hex",
        "+dram_file=dram.hex",
        "+vcd_dir=waves",
        "+quiet_commit",
        "+unknown_for_rtl",
        "first.elf",
        "ignored.elf",
    });

    expect(config.no_difftest, "parse +no_difftest");
    expect(config.ecall_exit, "parse +ecall_exit");
    expect(config.difftest_context_count == 32,
           "parse hexadecimal context");
    expect(config.signature_reg == 31,
           "parse hexadecimal signature register");
    expect(config.signature_pass == 077,
           "parse base-zero signature pass value");
    expect(config.signature_exit_enabled(),
           "enable signature exit when both values exist");
    expect(config.dataset_mode, "parse +dataset_mode");
    expect(!config.v2_mode, "+dataset_mode does not select strict v2 finish");
    expect(!config.dataset_flat_mmio,
           "legacy +dataset_flat_mmio does not enable v2 shadow RAM");
    expect(config.wave_requested, "parse +wave");
    expect(config.vcd_enabled(), "enable requested VCD");
    expect(config.detailed_commit_trace, "parse +trace");
    expect(config.max_cycles == 0x123, "parse hexadecimal max cycles");
    expect(config.progress_interval == 077,
           "parse base-zero progress interval");
    expect(config.history_size == 0x40, "parse hexadecimal history size");
    expect(config.hex_file_path == "irom.hex", "parse IROM path");
    expect(config.dram_file_path == "dram.hex", "parse DRAM path");
    expect(config.vcd_dir == "waves", "parse VCD directory");
    expect(config.elf_file_path == "first.elf",
           "keep first positional ELF");
}

void test_v2_aliases_and_wave_override()
{
    const SimConfig config = parse({
        "sim",
        "+v2_mode",
        "+v2_flat_mmio",
        "+vcd",
        "+no_wave",
    });

    expect(config.dataset_mode, "parse +v2_mode alias");
    expect(config.v2_mode, "record explicit +v2_mode");
    expect(config.dataset_flat_mmio, "parse +v2_flat_mmio alias");
    expect(config.wave_requested, "parse +vcd alias");
    expect(config.no_wave, "parse +no_wave");
    expect(!config.vcd_enabled(), "+no_wave overrides wave request");
}

void test_numeric_compatibility()
{
    const SimConfig zero_values = parse({
        "sim",
        "+difftest_context=invalid",
        "+max_cycles=invalid",
        "+progress_interval=0",
        "+history_size=",
    });

    expect(zero_values.difftest_context_count == 0,
           "invalid context follows strtoull zero result");
    expect(zero_values.max_cycles == 0,
           "invalid max cycles remains zero");
    expect(zero_values.progress_interval == 10000000ull,
           "zero progress interval restores historical default");
    expect(zero_values.history_size == 200,
           "zero history size restores historical default");

    const SimConfig last_value_wins = parse({
        "sim",
        "+max_cycles=1",
        "+max_cycles=2",
        "+progress_interval=3",
        "+progress_interval=4",
        "+history_size=5",
        "+history_size=6",
        "+hex_file=old.hex",
        "+hex_file=new.hex",
    });

    expect(last_value_wins.max_cycles == 2, "last max cycles wins");
    expect(last_value_wins.progress_interval == 4,
           "last progress interval wins");
    expect(last_value_wins.history_size == 6,
           "last history size wins");
    expect(last_value_wins.hex_file_path == "new.hex",
           "last IROM path wins");
}

void test_signature_requires_both_values()
{
    const SimConfig register_only =
        parse({"sim", "+signature_reg=31"});
    expect(register_only.signature_reg == 31,
           "retain signature register without pass value");
    expect(!register_only.signature_exit_enabled(),
           "register alone does not enable signature exit");

    const SimConfig pass_only =
        parse({"sim", "+signature_pass=0x600d"});
    expect(pass_only.signature_pass == 0x600d,
           "retain signature pass value without register");
    expect(!pass_only.signature_exit_enabled(),
           "pass value alone does not enable signature exit");

    const SimConfig invalid_values = parse({
        "sim",
        "+signature_reg=invalid",
        "+signature_pass=invalid",
    });
    expect(invalid_values.signature_reg == 0,
           "invalid signature register follows strtoull zero result");
    expect(invalid_values.signature_pass == 0,
           "invalid signature pass follows strtoull zero result");
    expect(invalid_values.signature_exit_enabled(),
           "presence of both signature values enables exit");
}

void test_signature_write_check()
{
    SimConfig config;

    expect(check_signature_write(config, true, 31, 1).status ==
               SignatureStatus::not_observed,
           "disabled signature ignores writes");

    config.signature_reg = 31;
    config.signature_pass = 1;

    expect(check_signature_write(config, false, 31, 1).status ==
               SignatureStatus::not_observed,
           "non-writing retirement is ignored");
    expect(check_signature_write(config, true, 10, 1).status ==
               SignatureStatus::not_observed,
           "non-target register write is ignored");

    const auto passed = check_signature_write(config, true, 31, 1);
    expect(passed.status == SignatureStatus::passed,
           "matching target write passes");
    expect(passed.reg == 31 && passed.value == 1 && passed.expected == 1,
           "passing signature carries diagnostic fields");

    const auto failed = check_signature_write(config, true, 31, 0xe1);
    expect(failed.status == SignatureStatus::failed,
           "first mismatching target write fails");
    expect(failed.reg == 31 && failed.value == 0xe1 &&
               failed.expected == 1,
           "failing signature carries diagnostic fields");
}

}  // namespace

int main()
{
    test_defaults();
    test_complete_argument_set();
    test_v2_aliases_and_wave_override();
    test_numeric_compatibility();
    test_signature_requires_both_values();
    test_signature_write_check();

    std::cout << "[PASS] simulation configuration and signature checks\n";
    return 0;
}
