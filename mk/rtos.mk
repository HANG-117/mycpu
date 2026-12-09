# ==============================================================================
# RT-Thread Nano 长镜像
# ==============================================================================

RTOS_NAME     = $(if $(filter coremark,$(RTOS_APP)),rtthread_coremark,rtthread_mycpu)
RTOS_BUILD    = mycpu_rtthread_nano/build
RTOS_ELF      = $(RTOS_BUILD)/$(RTOS_NAME).elf
RTOS_IROM_HEX = $(RTOS_BUILD)/$(RTOS_NAME).irom.hex
RTOS_DRAM_HEX = $(RTOS_BUILD)/$(RTOS_NAME).dram.hex

rtos: $(SIM)
	$(MAKE) -C mycpu_rtthread_nano RTTHREAD_APP=$(RTOS_APP) MYCPU_SIM_DIFFTEST=0 build
	@$(SIM) $(RTOS_ELF) +hex_file=$(RTOS_IROM_HEX) +dram_file=$(RTOS_DRAM_HEX) \
		+cpu_freq_mhz=$(CPU_MHZ) +no_difftest +quiet_commit +no_wave \
		+max_cycles=$(RTOS_MAX_CYCLES)
