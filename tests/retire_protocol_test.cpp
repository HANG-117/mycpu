#include <cstdlib>
#include <iostream>
#include <string>

#include "retire_protocol.hpp"

using mycpu::verify::RetireBundle;
using mycpu::verify::validate_retire_bundle;

static void expect_valid(const RetireBundle& bundle, const char* name)
{
    const std::string error = validate_retire_bundle(bundle);
    if (!error.empty()) {
        std::cerr << "[FAIL] " << name << ": " << error << "\n";
        std::exit(1);
    }
}

static void expect_invalid(const RetireBundle& bundle, const char* name)
{
    if (validate_retire_bundle(bundle).empty()) {
        std::cerr << "[FAIL] " << name << ": invalid bundle was accepted\n";
        std::exit(1);
    }
}

int main()
{
    RetireBundle empty{};
    expect_valid(empty, "empty cycle");

    RetireBundle single{};
    single[0].valid = true;
    single[0].pc = 0x80000000u;
    expect_valid(single, "single retirement");

    RetireBundle dual = single;
    dual[1].valid = true;
    dual[1].pc = 0x80000004u;
    expect_valid(dual, "dual retirement");

    RetireBundle hole = dual;
    hole[0].valid = false;
    expect_invalid(hole, "lane hole");

    RetireBundle unaligned = single;
    unaligned[0].pc = 0x80000002u;
    expect_invalid(unaligned, "unaligned PC");

    RetireBundle trap_with_younger = dual;
    trap_with_younger[0].trap = true;
    expect_invalid(trap_with_younger, "trap with younger retirement");

    std::cout << "[PASS] two-lane retirement protocol\n";
    return 0;
}
