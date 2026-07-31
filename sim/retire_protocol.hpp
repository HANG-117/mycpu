#pragma once

#include <array>
#include <cstdint>
#include <string>

namespace mycpu::verify {

// Architectural retirement is the only boundary observed by the reference
// model. Execution-unit completion order must never be exposed here.
struct RetirePacket {
    bool valid = false;
    uint32_t pc = 0;
    uint32_t inst = 0;
    bool rd_wen = false;
    uint8_t rd = 0;
    uint32_t rd_wdata = 0;
    bool trap = false;
};

using RetireBundle = std::array<RetirePacket, 2>;

inline std::string validate_retire_bundle(const RetireBundle& bundle)
{
    const auto& lane0 = bundle[0];
    const auto& lane1 = bundle[1];

    if (lane1.valid && !lane0.valid) {
        return "retire lane 1 is valid while older lane 0 is empty";
    }
    if (lane0.valid && (lane0.pc & 0x3u) != 0) {
        return "retire lane 0 PC is not 4-byte aligned";
    }
    if (lane1.valid && (lane1.pc & 0x3u) != 0) {
        return "retire lane 1 PC is not 4-byte aligned";
    }
    if (lane0.valid && lane0.trap && lane1.valid) {
        return "younger lane 1 retired in the same cycle as an older trap";
    }
    return {};
}

}  // namespace mycpu::verify
