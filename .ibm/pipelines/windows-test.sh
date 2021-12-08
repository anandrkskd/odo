#!/bin/bash 
set -x
apt-get update -y
apt-get install -y sshpass

LOGFILE="pr-${GIT_PR_NUMBER}-windows-tests-${BUILD_NUMBER}"
export REPO=${REPO:-"https://github.com/anandrkskd/odo"}
#copy test script inside /tmp/
sshpass -p $PASS scp -o StrictHostKeyChecking=no ./.ibm/pipelines/openshift-windows-tests.sh    Administrator@161.156.170.160:/tmp/openshift-windows-tests-${BUILD_NUMBER}.sh

#(
#execute test from the test script
sshpass -p $PASS ssh Administrator@161.156.170.160 -o StrictHostKeyChecking=no /tmp/openshift-windows-tests-${BUILD_NUMBER}.sh "${GIT_PR_NUMBER}" "${BUILD_NUMBER}" "${API_KEY}" "${IBM_OPENSHIFT_ENDPOINT}" "${LOGFILE}" "${REPO}"
#) |& tee "/tmp/${LOGFILE}"

# save log
source .ibm/pipelines/functions.sh
install_ibmcloud cloud-object-storage
install_gh
#sshpass -p $PASS scp  -o StrictHostKeyChecking=no Administrator@161.156.170.160:/tmp/${LOGFILE}   ${pwd}/${LOGFILE}    
save_logs "${LOGFILE}" "OpenShift Windows Tests"
RESULT=`sshpass -p $PASS ssh Administrator@161.156.170.160 -o StrictHostKeyChecking=no echo "/tmp/${BUILD_NUMBER}-exit_status"`

# cleanup 
sshpass -p $PASS ssh Administrator@161.156.170.160    -o StrictHostKeyChecking=no rm -rf /tmp/openshift-windows-tests-${BUILD_NUMBER}.sh

exit ${RESULT}