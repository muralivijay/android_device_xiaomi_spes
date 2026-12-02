# ROM source patches

color="\033[0;32m"
end="\033[0m"

echo -e "${color}Applying patches${end}"
sleep 1

# Remove spes product inherrit from aospa vendor tree
echo -e "${color}Removing spes product inherrit from aospa vendor tree for avoid conflict ${end}"
rm -rf vendor/aospa/products/spes

ANDROID_PRODUCTS_MK="vendor/aospa/products/AndroidProducts.mk"

if [ -f "$ANDROID_PRODUCTS_MK" ]; then
    sed -i \
        -e '/aospa_spes-userdebug/d' \
        -e '/spes\/aospa_spes\.mk/d' \
        "$ANDROID_PRODUCTS_MK"
fi

# Kernel & Vendor Sources
echo -e "${color}clone spes vendortree ${end}"
git clone --depth=1 https://github.com/muralivijay/android_vendor_xiaomi_spes.git -b 17 vendor/xiaomi/spes
echo -e "${color}clone spes kernel source ${end}"
git clone --depth=1 https://github.com/muralivijay/kernel_xiaomi_spes -b celerity kernel/xiaomi/spes

# Hardware/Xiaomi
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mtdservice/1.3
rm -fr hardware/xiaomi/interfaces/xiaomi/hardware/mfidoca/1.0

# HALS
echo -e "${color}cloning audio HAL ${end}"
git clone https://github.com/muralivijay/android_hardware_qcom_audio.git -b celerity-bengal vendor/qcom/opensource/audio-hal/primary-hal

# Replace QCOM sm8250 media HAL with LineageOS version (idempotent)
MEDIA_HAL_DIR="hardware/qcom/media"
LOS_MEDIA_REPO="https://github.com/LineageOS/android_hardware_qcom_media"
LOS_MEDIA_BRANCH="lineage-24.0-caf-sm8250"

if [ ! -d "$MEDIA_HAL_DIR/.git" ] || ! git -C "$MEDIA_HAL_DIR" remote -v 2>/dev/null | grep -q "LineageOS/android_hardware_qcom_media"; then
    echo -e "${color}Cloning LineageOS media HAL ($LOS_MEDIA_BRANCH) into $MEDIA_HAL_DIR... ${end}"
    rm -rf "$MEDIA_HAL_DIR"
    git clone --depth=1 "$LOS_MEDIA_REPO" -b "$LOS_MEDIA_BRANCH" "$MEDIA_HAL_DIR"
fi

# Clone LineageOS legacy-um sepolicy_vndr when TARGET_EXCLUDE_QCOM_SEPOLICY := true
BOARD_CONFIG="device/xiaomi/spes/BoardConfig.mk"
SEPOLICY_DIR="device/qcom/sepolicy_vndr/legacy-um"
LOS_SEPOLICY_REPO="https://github.com/LineageOS/android_device_qcom_sepolicy_vndr.git"
LOS_SEPOLICY_BRANCH="lineage-24.0-legacy-um"

if grep -Eq '^[[:space:]]*TARGET_EXCLUDE_QCOM_SEPOLICY[[:space:]]*:=[[:space:]]*true' "$BOARD_CONFIG" 2>/dev/null; then
    if [ ! -d "$SEPOLICY_DIR/.git" ] || ! git -C "$SEPOLICY_DIR" remote -v 2>/dev/null | grep -q "LineageOS/android_device_qcom_sepolicy_vndr"; then
        echo "Cloning LineageOS sepolicy_vndr ($LOS_SEPOLICY_BRANCH) into $SEPOLICY_DIR..."
        rm -rf "$SEPOLICY_DIR"
        mkdir -p "$(dirname "$SEPOLICY_DIR")"
        git clone --depth=1 "$LOS_SEPOLICY_REPO" -b "$LOS_SEPOLICY_BRANCH" "$SEPOLICY_DIR"
    fi
fi

# patchs
echo -e "${color}apply patch to remove sounddose from audio interfaces ${end}"
cp device/xiaomi/spes/patchs/0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch hardware/interfaces
cd hardware/interfaces && git apply 0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch
cd ../../
