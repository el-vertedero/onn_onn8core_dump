#!/system/bin/sh

echo "$0 start with $1";

function wait_sdcard()
{
TIMEOUT=5
LOG_READY=`/system/bin/getprop sys.journey.log.ready 0`
if test "$LOG_READY" = "0"
then
    echo "wait storage , check it every "$TIMEOUT sec
    while true
    do
        if [ ! -d /sdcard  ];then
            sleep $TIMEOUT
        else
            echo sdcard exist
            break
        fi
    done

    # make it ready
    /system/bin/setprop sys.journey.log.ready 1
else
  	echo "LOG_READY"
fi
}

# $1 is log path
# $2 is match , like Battery_Log_*.csv
function zip_log()
{
ZIP_PATH=$1
MATCH=$2
echo zip and clean the old log in $ZIP_PATH with $MATCH
pushd=$(pwd)
#make sure it have some path
mkdir -p $ZIP_PATH
cd $ZIP_PATH
pwd
find ./ -type file -maxdepth 1 -name $MATCH -exec journey.log.tar.gz.sh {} \;
cd $pushd
}

wait_sdcard

# date path
DATE_INFO=`date  "+%Y_%m%d_%H%M"`
BATTERY_LOG_PATH=/sdcard/Logs/Battery_Logs
mkdir -p $BATTERY_LOG_PATH

# make new folder name
LOG_INDEX=`ls -l $BATTERY_LOG_PATH | grep "Battery_Log_" | wc -l`
LOG_FORMAT_INDEX=`printf %04d $LOG_INDEX`
echo "$0 LOG_FORMAT_INDEX $LOG_FORMAT_INDEX";
BATTERY_LOG_DATE_PATH=$BATTERY_LOG_PATH"/Battery_Log_"$LOG_FORMAT_INDEX"_"$DATE_INFO.csv

echo "$0 log with $BATTERY_LOG_DATE_PATH";


zip_log $BATTERY_LOG_PATH Battery_Log_*.csv

EXT_ARG=`/system/bin/getprop persist.debug.log.battery.ext`

journey_uevent_log -s power_supply -u /sys/class/power_supply/battery/uevent -u /sys/class/power_supply/usb/uevent -c $BATTERY_LOG_DATE_PATH  $EXT_ARG 
