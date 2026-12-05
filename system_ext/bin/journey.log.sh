#!/system/bin/sh

echo "$0 start with $1";

# cp a/* b if a exists
#
# $1 from dir, Don't end with /
# $2 to dir, Don't end with /
#
function cp_file_if_dir_exists()
{
    DIRECTORY=$1
    if [ "`ls -A $DIRECTORY`" = "" ]; then
      echo "$DIRECTORY is indeed empty, skip"
    else
      echo "$DIRECTORY is not empty"
      mkdir -p $2
      /system/bin/cp -fv $1/* $2/
    fi
}
# mv a/* b if a exists
function mv_file_if_dir_exists()
{
    DIRECTORY=$1
    if [ "`ls -A $DIRECTORY`" = "" ]; then
      echo "$DIRECTORY is indeed empty, skip"
    else
      echo "$DIRECTORY is not empty"
      mkdir -p $2
      /system/bin/mv -fv $1/* $2/
    fi
}

#
# $1 prop name
# exit if prop not none
function exit_if_prop_val_is_not_none()
{
    PIDS_PROP=$1
    PIDS_VALUE=`/system/bin/getprop $1 none`
    echo  "$1 = $PIDS_VALUE"
    if test "$PIDS_VALUE" != "none"
    then
    echo  "prop $1 value $PIDS_VALUE is not none, exit."
    exit 0
    fi

}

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
            echo "wait storage , check it every "$TIMEOUT sec
            sleep $TIMEOUT
        else
            echo "sdcard exist"
            break
        fi
    done

    # make it ready
    /system/bin/setprop sys.journey.log.ready 1
else
  	echo "LOG_READY"
fi
}


echo "journey.log.sh begin"
wait_sdcard
echo "journey.log.sh SD sdcard ready"

OPT=$1
echo  "OPT = $OPT";

OPT2=$2
echo  "OPT2 = $OPT2";

TCPDUMP=`/system/bin/getprop persist.journey.log.tcpdump 0`
echo  "TCPDUMP = $TCPDUMP";

# check stop part 
if test "$OPT" = "stop_mobile"
then
echo "journey.log.sh try stop mobile log"
MOBILE_PID=`/system/bin/getprop sys.journey.log.mobile.pid none`
echo  "MOBILE_PID = $MOBILE_PID";
if test "$MOBILE_PID" = "none"
then
echo  "nothing to kill for stop_mobile"
else
echo  "try to kill mobile process $MOBILE_PID"
# SIGINT
kill -2 $MOBILE_PID
echo  "kill return $? , set pid prop to none";
/system/bin/setprop sys.journey.log.mobile.pid "none"
/system/bin/setprop sys.journey.log.mobile.ready "false"
fi
echo "journey.log.sh stop mobile end"
exit 0
fi # check stop part 


echo check log start part

# date and index path
DATE_INFO=`date  "+%Y_%m%d_%H%M"`
LOG_PATH=`/system/bin/getprop persist.journey.mobile.path /sdcard/Logs`
AP_LOG_PATH=$LOG_PATH/AP_Logs
# log parameters
LOG_NUM_MAX=`/system/bin/getprop persist.journey.log.num 10`
LOG_SIZE_MAX=`/system/bin/getprop persist.journey.log.size 50000`

echo zip and clean the old log
pushd=$(pwd)

echo "current dir $pushd"
#make sure it have some path
mkdir -p $AP_LOG_PATH
cd $AP_LOG_PATH
pwd
find ./ -type d -maxdepth 1 -name "APLog_*" -exec journey.log.tar.gz.sh {} \;
cd $pushd

# make new folder name
LOG_INDEX=`ls -l $AP_LOG_PATH | grep "APLog_" | wc -l`
LOG_FORMAT_INDEX=`printf %04d $LOG_INDEX`
echo "$0 LOG_FORMAT_INDEX $LOG_FORMAT_INDEX";
AP_LOG_DATE_PATH=$AP_LOG_PATH"/APLog_"$LOG_FORMAT_INDEX"_"$DATE_INFO

echo "$0 log with $AP_LOG_DATE_PATH";

mkdir -p $AP_LOG_DATE_PATH

DATA_AVAIL=`df /data  | sed -n '2p' | cut -F 4`

echo "$0 DATA_AVAIL $DATA_AVAIL"

if [ 512000 -gt $DATA_AVAIL ]; then
echo "DATA_AVAIL not enough , stop log anything";
exit -1;
fi;

/system/bin/cp /system/build.prop $AP_LOG_DATE_PATH/build.prop
/system/bin/getprop  > $AP_LOG_DATE_PATH/getprop.prop

if test "$OPT" = "mobile"
then
    echo  "catch android log at $AP_LOG_DATE_PATH"
    exit_if_prop_val_is_not_none sys.journey.log.mobile.pid

    /system/bin/cp -fv /sys/fs/pstore/console-ramoops-0 $AP_LOG_DATE_PATH/last_kmsg.txt &
    /system/bin/cp -fv /data/journey_log/logfs/uefi.log $AP_LOG_DATE_PATH/uefi.log &
    cp_file_if_dir_exists /data/journey_log/boot $AP_LOG_DATE_PATH/boot &
    cp_file_if_dir_exists /data/journey_log/boot.last $AP_LOG_DATE_PATH/boot.last &
    cp_file_if_dir_exists /data/journey_log/logfs $AP_LOG_PATH/uefi &    
    cp_file_if_dir_exists /mnt/journey/persist/rescue $AP_LOG_PATH/rescue &
    cp_file_if_dir_exists /mnt/journey/persist/rescue.last $AP_LOG_PATH/rescue.last &
    # Use mv to avoid full data space
    mv_file_if_dir_exists /data/anr $AP_LOG_PATH/anr &
    mv_file_if_dir_exists /data/tombstones $AP_LOG_PATH/tombstones &
    # start log catch process
if test "$TCPDUMP" = "1"
then
    tcpdump -i any -s 0 -l -w $AP_LOG_DATE_PATH/tcpdump_$DATE_INFO.pcap 'not ether proto 0xda1a' &
    log_pid_tcpdump=$!
    echo  "log_pid_tcpdump=$!";
fi
    /system/bin/logcat -G 8M
    /system/bin/logcat -b crash -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_crash_$DATE_INFO.log &
    log_pid_crash=$!
    echo  "log_pid_crash=$log_pid_crash";
    /system/bin/logcat -b events -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_events_$DATE_INFO.log &
    log_pid_events=$!
    echo  "log_pid_events=$log_pid_events";
    /system/bin/logcat -b radio -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_radio_$DATE_INFO.log &
    log_pid_radio=$!
    echo  "log_pid_radio=$log_pid_radio";
	/system/bin/logcat -b kernel -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_kernel_$DATE_INFO.log &
    log_pid_kernel=$!
    echo  "log_pid_kernel=$log_pid_kernel";
    /system/bin/dmesg -Tw >> $AP_LOG_DATE_PATH/logcat_dmesg_$DATE_INFO.log &
    log_pid_dmesg=$!
    echo  "log_pid_dmesg=$log_pid_dmesg";
	/system/bin/logcat -b system -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_system_$DATE_INFO.log &
    log_pid_system=$!
    echo  "log_pid_system=$log_pid_system";
	/system/bin/logcat -b main -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_main_$DATE_INFO.log &
    log_pid_main=$!
    echo  "log_pid_main=$log_pid_main";
    #/system/bin/logcat -b all -v threadtime -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_all_$DATE_INFO.log &
    #log_pid_all=$!
    #echo  "log_pid_all=$log_pid_all";
    #/system/bin/logcat -n $LOG_NUM_MAX -r $LOG_SIZE_MAX -f $AP_LOG_DATE_PATH/logcat_$DATE_INFO.log &
    #log_pid_default=$!
    #echo  "log_pid_default=$!";
    #/system/bin/setprop sys.journey.log.mobile.pid "$log_pid_tcpdump $log_pid_crash $log_pid_events $log_pid_radio $log_pid_kernel $log_pid_all $log_pid_default"
    /system/bin/setprop sys.journey.log.mobile.pid "$log_pid_tcpdump $log_pid_system $log_pid_kernel $log_pid_main"
    echo  "catch logcat pid `/system/bin/getprop sys.journey.log.mobile.pid`"
    /system/bin/setprop sys.journey.log.mobile.ready "true"
    #echo  "wait log_pid_default $log_pid_default"
    echo  "wait log_pid_all $log_pid_all"
    wait $log_pid_main
    echo  "catch android exit"
else
    echo  "unknow option, nothing to do"
fi # test "$OPT" = "tcpdump"
