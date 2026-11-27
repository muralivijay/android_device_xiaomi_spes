# ROM source patches

color="\033[0;32m"
end="\033[0m"

echo -e "${color}Applying patches${end}"
sleep 1

# Kernel & Vendor Sources
git clone --depth=1 https://github.com/muralivijay/android_vendor_xiaomi_spes.git -b 17 vendor/xiaomi/spes
git clone --depth=1 https://github.com/muralivijay/kernel_xiaomi_spes -b main-a16-sm8250-base kernel/xiaomi/spes

# Hardware/Xiaomi
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mtdservice/1.3
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mfidoca/1.0

# HALS
echo -e "${color}cloning audio HAL ${end}"
rm -rf vendor/qcom/opensource/audio-hal/primary-hal
git clone https://github.com/muralivijay/android_hardware_qcom_audio.git -b lineage-24.0-caf-sm8250 vendor/qcom/opensource/audio-hal/primary-hal

echo -e "${color}cloning display HAL ${end}"
rm -rf hardware/qcom/display
git clone https://github.com/muralivijay/android_hardware_qcom_display.git -b lineage-24.0-caf-sm8250 hardware/qcom/display

# patchs
echo -e "${color}apply patch to remove sounddose from audio interfaces ${end}"
cp device/xiaomi/spes/patchs/0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch hardware/interfaces
cd hardware/interfaces && git apply 0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch
cd ../../
