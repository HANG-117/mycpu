#pragma once

#include <cstdint>

#include "sim_config.hpp"

namespace mycpu::verify {

enum class SignatureStatus {
    not_observed,
    passed,
    failed,
};

struct SignatureCheck {
    SignatureStatus status = SignatureStatus::not_observed;
    uint32_t reg = 0;
    uint32_t value = 0;
    uint32_t expected = 0;
};

// This helper is intentionally free of simulator state and side effects.  The
// caller decides when a retired GPR write is architecturally safe to inspect
// and owns reporting/termination.
inline SignatureCheck check_signature_write(const SimConfig& config,
                                              bool rd_wen,
                                              uint32_t rd,
                                              uint32_t rd_wdata)
{
    SignatureCheck check;
    if (!config.signature_exit_enabled() || !rd_wen ||
        rd != *config.signature_reg) {
        return check;
    }

    check.reg = rd;
    check.value = rd_wdata;
    check.expected = *config.signature_pass;
    check.status = (rd_wdata == check.expected)
                       ? SignatureStatus::passed
                       : SignatureStatus::failed;
    return check;
}

}  // namespace mycpu::verify
