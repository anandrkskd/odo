#!/bin/bash

GIT_PR_NUMBER="$1"
BUILD_NUMBER="$2"
API_KEY="$3"
IBM_OPENSHIFT_ENDPOINT="$4"
LOGFILE="$5"
REPO="$6"

cleanup() {
    #cleanup the cloned repo
    popd
    #check if build already exists
    if [ -d "$BUILD_NUMBER" ]; then
        rm -rf $BUILD_NUMBER
    fi
}

cleanup

git clone $REPO $BUILD_NUMBER

pushd $BUILD_NUMBER

git fetch -v origin pull/${GIT_PR_NUMBER}/head:pr${GIT_PR_NUMBER}
git checkout main
git merge pr${GIT_PR_NUMBER} --no-edit

#setup GO ENV variables

# Create a bin directory whereever script runs. This will be where all binaries that need to be in PATH will reside.
mkdir bin artifacts
# Change the default location of go bin directory (without affecting GOPATH). This is where compiled binaries will end up by default
# for eg go get ginkgo later on will produce ginkgo binary in GOBIN
export GOBIN="$(pwd)/bin"
export GOBIN_TEMP=$GOBIN
# Set kubeconfig to current dir. This ensures no clashes with other test runs
export KUBECONFIG="$(pwd)/config"
export ARTIFACT_DIR=${ARTIFACT_DIR:-"$(pwd)/artifacts"}
export CUSTOM_HOMEDIR=$ARTIFACT_DIR
export WORKDIR=${WORKDIR:-"$(pwd)"}
export GOCACHE=$(pwd)/.gocache && mkdir $GOCACHE
export PATH=$PATH:$GOBIN

export SKIP_USER_LOGIN_TESTS="true"

oc login -u apikey -p "${API_KEY}" "${IBM_OPENSHIFT_ENDPOINT}"

#run the tests
#(
error=0
set -x
# make install || error=1
# make test-integration-devfile || error=1
# if [[ $? -ne 0 || error -ne 1 ]] ; then
#     echo skiping
# else
# fi
# make test-integration || error=1
# make test-operator-hub || error=1
# make test-cmd-login-logout || error=1
# make test-cmd-project || error=1
# make test-e2e-devfile || error=1
#) |& tee "/tmp/${LOGFILE}"

for i in install test-integration-devfile test-integration test-operator-hub test-cmd-login-logout test-cmd-project test-e2e-devfile; do
    make $i || error=1
    if [ $error -eq 1 ]; then
        echo "test failed,skipping other tests"
        break
    fi
done

# cleanup

# exit ${RESULT}
echo "test completed"
exit