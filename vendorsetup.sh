# ROM source patches

color="\033[0;32m"
end="\033[0m"

echo -e "${color}Applying patches${end}"
sleep 1

# Remove pixel headers to avoid conflicts
rm -rf hardware/google/pixel/kernel_headers/Android.bp

# Kernel & Vendor Sources
[ -d vendor/xiaomi/spes ] || git clone --depth=1 https://github.com/muralivijay/android_vendor_xiaomi_spes.git -b 17 vendor/xiaomi/spes
[ -d kernel/xiaomi/spes ] || git clone --depth=1 https://github.com/muralivijay/kernel_xiaomi_spes -b main-a16-sm8250-base kernel/xiaomi/spes

# Hardware/Xiaomi
rm -fr hardware/xiaomi
git clone https://github.com/LineageOS/android_hardware_xiaomi hardware/xiaomi
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mtdservice/1.3
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mfidoca/1.0

# HALS
echo -e "${color}cloning audio HAL ${end}"
rm -rf hardware/qcom-caf/sm8250/audio
git clone https://github.com/muralivijay/android_hardware_qcom_audio.git -b lineage-24.0-caf-sm8250 hardware/qcom-caf/sm8250/audio

echo -e "${color}cloning display HAL ${end}"
rm -rf hardware/qcom-caf/sm8250/display
git clone https://github.com/muralivijay/android_hardware_qcom_display.git -b lineage-24.0-caf-sm8250 hardware/qcom-caf/sm8250/display

# Sepolicy fix for imsrcsd
echo -e "${color}Switch back to legacy imsrcsd sepolicy${end}"
rm -rf device/qcom/sepolicy_vndr/legacy-um/qva/vendor/bengal/ims/imsservice.te
cp device/qcom/sepolicy_vndr/legacy-um/qva/vendor/bengal/legacy-ims/hal_rcsservice.te device/qcom/sepolicy_vndr/legacy-um/qva/vendor/bengal/ims/hal_rcsservice.te

# patchs
echo -e "${color}apply patch to remove sounddose from audio interfaces ${end}"
sounddose_patch=0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch
cp device/xiaomi/spes/patchs/$sounddose_patch hardware/interfaces
if git -C hardware/interfaces apply --check $sounddose_patch; then
    git -C hardware/interfaces apply $sounddose_patch
elif git -C hardware/interfaces apply --reverse --check $sounddose_patch; then
    echo "sounddose patch already applied"
else
    echo "WARNING: sounddose patch does not apply cleanly" >&2
fi

# Apply frameworks/opt/telephony patch for QtiTelephonyComponentFactory injection
TELEPHONY_PATCH="device/xiaomi/spes/patchs/0001-TelephonyComponentFactory-Change-InjectedComponents-.patch"
if [ -f "$TELEPHONY_PATCH" ]; then
    if git -C frameworks/opt/telephony apply --reverse --check "../../../../$TELEPHONY_PATCH" >/dev/null 2>&1; then
        echo "spes: frameworks/opt/telephony patch already applied"
    elif git -C frameworks/opt/telephony apply --check "../../../../$TELEPHONY_PATCH" >/dev/null 2>&1; then
        git -C frameworks/opt/telephony am "$PWD/$TELEPHONY_PATCH" 2>/dev/null || \
            git -C frameworks/opt/telephony apply "$PWD/$TELEPHONY_PATCH"
        echo "spes: Applied frameworks/opt/telephony patch"
    else
        echo "spes: WARNING - Failed to apply $TELEPHONY_PATCH"
    fi
fi

# Rename conflicting qti_kernel_headers in source
sed -i 's/"qti_kernel_headers"/"qti_kernel_headers_old"/g' vendor/lineage/build/soong/Android.bp
