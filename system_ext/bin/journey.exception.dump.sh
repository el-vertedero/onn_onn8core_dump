#!/system/bin/sh

echo "journey exception dump start"

if [ ! -d /sdcard  ];then
  echo sdcard not exist
  exit -1
else
  echo sdcard exist
fi

TAG=`/system/bin/getprop debug.journey.exception.tag`
PID=`/system/bin/getprop debug.journey.exception.pid`
TRACEFILE=`/system/bin/getprop debug.journey.exception.tracefile`
TOMBSTONE=`/system/bin/getprop debug.journey.exception.tombstone`

SDCARD_EXP_PATH=/sdcard/Logs/Exception

NUM_INFO="0"
LOG_NUM_MAX=`/system/bin/getprop persist.journey.exception.num 10`

DATA_AVAIL=`df data  | sed -n '2p' | cut -F 4`
if [ 512000 -gt $DATA_AVAIL ]; then
echo "DATA_AVAIL not enough , stop log anything";
exit -1;
fi;

LOG_NUM=`ls $SDCARD_EXP_PATH -l| grep "^d" | wc -l`

function UPDATE_TOMBSTONE() {
    #tombstone maybe delay , use func to get it when realy use it
    TOMBSTONE=`/system/bin/getprop debug.journey.exception.tombstone`
    echo TOMBSTONE file path update to $TOMBSTONE
}

dump_logs()
{
	DATA_EXP_PATH=/data/journey_exp
	SDCARD_EXP_CURRENT_PATH=$SDCARD_EXP_PATH/EXP_0"$NUM_INFO"
	echo dump $TAG $PID $TOMBSTONE to $SDCARD_EXP_CURRENT_PATH
	mkdir -p $SDCARD_EXP_CURRENT_PATH

	/system/bin/mv -v $DATA_EXP_PATH/exp_main.txt $SDCARD_EXP_CURRENT_PATH/_exp_main_pid_"$PID"_$TAG.txt
	/system/bin/mv -v "$TRACEFILE" $SDCARD_EXP_CURRENT_PATH/TRACEFILE.txt

	echo dump proc info
	/system/bin/cat /proc/$PID/cmdline > $SDCARD_EXP_CURRENT_PATH/PROCESS_CMDLINE
	/system/bin/cat /proc/$PID/environ > $SDCARD_EXP_CURRENT_PATH/PROCESS_ENVIRONMENT
	/system/bin/ls -al /proc/$PID/fd > $SDCARD_EXP_CURRENT_PATH/PROCESS_FILE_STATE
	/system/bin/cat /proc/$PID/maps > $SDCARD_EXP_CURRENT_PATH/PROCESS_MAPS
	/system/bin/cat /proc/$PID/oom_adj > $SDCARD_EXP_CURRENT_PATH/PROCESS_OOM_ADJ
	/system/bin/cat /proc/$PID/oom_score > $SDCARD_EXP_CURRENT_PATH/PROCESS_OOM_SCORE
	/system/bin/cat /proc/$PID/sched > $SDCARD_EXP_CURRENT_PATH/PROCESS_SCHED
	/system/bin/cat /proc/$PID/smaps > $SDCARD_EXP_CURRENT_PATH/PROCESS_SHOWMAP
	/system/bin/cat /proc/$PID/status > $SDCARD_EXP_CURRENT_PATH/PROCESS_STATE

	echo dump kernel info
	/system/bin/cat /proc/version /proc/cmdline /system/build.prop > $SDCARD_EXP_CURRENT_PATH/SYS_VERSION_INFO
	/system/bin/cat /proc/vmstat > $SDCARD_EXP_CURRENT_PATH/SYS_VIRTUAL_MEMORY_STATS
	/system/bin/cat /proc/vmallocinfo > $SDCARD_EXP_CURRENT_PATH/SYS_VMALLOC_INFO
	/system/bin/cat /proc/zoneinfo > $SDCARD_EXP_CURRENT_PATH/SYS_ZONEINFO
	/system/bin/cat /proc/meminfo > $SDCARD_EXP_CURRENT_PATH/SYS_MEMINFO	
	/system/bin/cat /sys/kernel/debug/wakeup_sources > $SDCARD_EXP_CURRENT_PATH/SYS_KERNEL_WAKELOCKS

	echo dump binder info
	/system/bin/echo "------------BINDER FAILED TRANSACTION LOG:" > $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/cat /sys/kernel/debug/binder/failed_transaction_log >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/echo "------------BINDER TRANSACTION LOG:" >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/cat /sys/kernel/debug/binder/transaction_log >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/echo "------------BINDER TRANSACTIONS:" >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/cat /sys/kernel/debug/binder/transactions >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/echo "------------BINDER STATS:" >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/cat /sys/kernel/debug/binder/stats >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/echo "------------BINDER STATE:" >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	/system/bin/cat /sys/kernel/debug/binder/state >> $SDCARD_EXP_CURRENT_PATH/SYS_BINDER_INFO
	
	echo dump driver info
		
	echo dump misc info
	/system/bin/df > $SDCARD_EXP_CURRENT_PATH/SYS_FILE_SYSTEMS
	/system/bin/mount > $SDCARD_EXP_CURRENT_PATH/SYS_MEMORY_INFO
	/system/bin/iptables -L > $SDCARD_EXP_CURRENT_PATH/SYS_NETWORK_STATE
	/system/bin/ps -A -T > $SDCARD_EXP_CURRENT_PATH/SYS_PROCESSES_AND_THREADS

	echo dump android info
	/system/bin/cat /data/system/packages.xml > $SDCARD_EXP_CURRENT_PATH/SYS_PACKAGE_SETTINGS
	/system/bin/getprop > $SDCARD_EXP_CURRENT_PATH/SYS_PROPERTIES
	/system/bin/lsof -p $PID > $SDCARD_EXP_CURRENT_PATH/SYS_LSOF
	
	echo dumpsys info
	/system/bin/dumpsys -t 20 meminfo > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_MEMINFO
	/system/bin/dumpsys SurfaceFlinger > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_SURFACEFLINGER
	/system/bin/dumpsys input > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_INPUT
	/system/bin/dumpsys window > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_WINDOW
	/system/bin/dumpsys activity > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_ACTIVITY
	/system/bin/dumpsys activity top > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_ACTIVITY_TOP
	/system/bin/dumpsys dbinfo > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_DBINFO
	/system/bin/dumpsys TPS > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_TPS
	/system/bin/dumpsys TCS > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_TCS
	/system/bin/dumpsys activity top anr > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_TOP_ANR
	/system/bin/dumpsys activity b > $SDCARD_EXP_CURRENT_PATH/DUMPSYS_BOARDCAST
	/system/bin/mv  $DATA_EXP_PATH/hprof/* $SDCARD_EXP_CURRENT_PATH

    # tombstone will slow , we got it at end
    UPDATE_TOMBSTONE
	/system/bin/cp -v "$TOMBSTONE" $SDCARD_EXP_CURRENT_PATH/TOMBSTONE.txt


    # get log at end
	echo dump logcat info
	/system/bin/logcat -b events -d -t 5000 -f $SDCARD_EXP_CURRENT_PATH/SYS_ANDROID_EVENT_LOG &
	/system/bin/logcat -b radio -d -t 5000 -f $SDCARD_EXP_CURRENT_PATH/SYS_ANDROID_RADIO_LOG &
	/system/bin/logcat -b kernel -d -t 5000 -f $SDCARD_EXP_CURRENT_PATH/SYS_ANDROID_KERNEL_LOG &
	/system/bin/logcat -b crash -d -f $SDCARD_EXP_CURRENT_PATH/SYS_CRASH_LOG &
	/system/bin/logcat -d -f $SDCARD_EXP_CURRENT_PATH/SYS_ANDROID_LOG &
	/system/bin/logcat -b all -d -f $SDCARD_EXP_CURRENT_PATH/SYS_ALL_LOG &
	/system/bin/cat /etc/event-log-tags > $SDCARD_EXP_CURRENT_PATH/SYS_EVENT_LOG_TAGS

	echo "dump_logs -- $NUM_INFO"
}

trim_logs()
{
	echo "trim_logs , delete the oldest one";
	rm -rf $SDCARD_EXP_PATH/EXP_0	
	rm -rf $SDCARD_EXP_PATH/EXP_00
	rm -rf $SDCARD_EXP_PATH/EXP_000
	NUM_INFO=`expr $LOG_NUM_MAX - 1`
	N="1"
	while [ $N -lt $LOG_NUM_MAX ]
	do 
		TEMP=`expr $N - 1`
		mv -v $SDCARD_EXP_PATH/EXP_0$N $SDCARD_EXP_PATH/EXP_0$TEMP;
		N=`expr $N + 1`
	done
}

if test "$TAG" = ""
then
	echo "*****************journey exp dump fail!!!!!!************************$TAG _ $PID";	
else
	echo "LOG_NUM $LOG_NUM LOG_NUM_MAX $LOG_NUM_MAX";
	if [ $LOG_NUM -lt $LOG_NUM_MAX ]
	then
		NUM_INFO=$LOG_NUM;
		dump_logs;
	else
		echo "*****************journey exp dump file more than $LOG_NUM_MAX !!!!!!************************$LOG_NUM";
		trim_logs;
		dump_logs;
	fi

fi

echo "journey exception dump completed";
