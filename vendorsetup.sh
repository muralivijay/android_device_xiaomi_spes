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
rm -rf vendor/qcom/opensource/audio-hal/primary-hal
git clone https://github.com/muralivijay/android_hardware_qcom_audio.git -b celerity-bengal vendor/qcom/opensource/audio-hal/primary-hal

# patchs
echo -e "${color}apply patch to remove sounddose from audio interfaces ${end}"
cp device/xiaomi/spes/patchs/0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch hardware/interfaces
cd hardware/interfaces && git apply 0001-interfaces-kill-android.hardware.audio.sounddose-ven.patch
cd ../../
