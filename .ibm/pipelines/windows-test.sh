#!/bin/bash 
apt-get update -y
apt-get install -y sshpass
source .ibm/pipelines/functions.sh

#copy test script inside /tmp/
sshpass -p $PASS scp  ./.ibm/pipelines/openshift-windows-tests.sh    Administrator@161.156.170.160:/tmp/openshift-windows-tests.sh

#execute test from the test script
sshpass -p $PASS ssh Administrator@161.156.170.160    -o StrictHostKeyChecking=no /tmp/openshift-windows-tests.sh ${GIT_PR_NUMBER} ${BUILD_NUMBER} 

# save log
sshpass -p $PASS scp   Administrator@161.156.170.160:/tmp/${LOGFILE}   ${pwd}/${LOGFILE}    
save_logs "${LOGFILE}" "OpenShift Tests"

# cleanup 
sshpass -p $PASS ssh Administrator@161.156.170.160    -o StrictHostKeyChecking=no rm -rf /tmp/openshift-windows-tests.sh 
