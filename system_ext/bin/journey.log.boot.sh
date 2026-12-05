#!/system/bin/sh

echo "$0 start with $1";

AP_BOOT_LOG_PATH=/data/journey_log/boot
AP_BOOT_LOG_PATH_LAST=$AP_BOOT_LOG_PATH.last
DATE_INFO=`date  "+%Y_%m%d_%H%M"`

DATA_AVAIL=`df data  | sed -n '2p' | cut -F 4`
if [ 256000 -gt $DATA_AVAIL ]; then
echo "DATA_AVAIL not enough , stop log anything";
exit -1;
fi;

echo remove old
rm -rfv $AP_BOOT_LOG_PATH_LAST
echo rename new to old
mv -fv $AP_BOOT_LOG_PATH $AP_BOOT_LOG_PATH_LAST
echo make new path
mkdir -p $AP_BOOT_LOG_PATH
echo save the boot log
TIMEOUT=300s
echo "time out $TIMEOUT log at $AP_BOOT_LOG_PATH";
timeout -v $TIMEOUT logcat -b all -f $AP_BOOT_LOG_PATH/logcat_all.log &
echo "$! Terminated";
echo "time out $TIMEOUT log at $AP_BOOT_LOG_PATH";
timeout -v $TIMEOUT /system/bin/cat /proc/kmsg >> $AP_BOOT_LOG_PATH/logcat_kmsg_$DATE_INFO.log
echo "$! Terminated";