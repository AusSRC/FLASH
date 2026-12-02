#!/bin/bash


#######################################################################################################

TESTING=$1
SBIDARR=()
SBIDARY=()
SBIDARRAY=()

IFS=","

echo "Querying CASDA"
# Query CASDA for new sbids, but don't download anything
python3 $FLASHDB/db_utils.py -m GETNEWSBIDS -e $CASDA_EMAIL -p $CASDA_PWD -pw $DB_PASSWORD -ht $DB_HOST -db $DB_NAME -dbu $DB_USER -r -n > new_sbids.log
output=$( tail -n 1 new_sbids.log)
sbids=${output:1: -1}
if test "$output" == "[]"
then
    echo "No sbids to process"
    exit
else
    echo "Starting spectral processing of new SBIDS $sbids at $HPC_PLATFORM"
fi

if [ "$TESTING" != "-t" ]; then
    echo "Copying new_sbids.log to $HPC_USER@$HPC_PLATFORM:$CRONDIR"
    scp new_sbids.log $HPC_USER@$HPC_PLATFORM:$CRONDIR

    # Trigger spectral processing on HPC
    echo "Triggering $CRONDIR/casda_download_and_spectral.sh"
    ssh $HPC_USER@$HPC_PLATFORM "cd $CRONDIR; ./casda_download_and_spectral.sh &> ~/spectral.log;"
    scp $HPC_USER@$HPC_PLATFORM:~/spectral.log $CRONDIR
fi
