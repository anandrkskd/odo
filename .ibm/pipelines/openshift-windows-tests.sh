#!/bin/bash

GIT_PR_NUMBER="$1"
BUILD_NUMBER="$2"
API_KEY="$3"
IBM_OPENSHIFT_ENDPOINT="$4"
LOGFILE="$5"
REPO="$6"

checkAndExit() {
    if [ $? -ne 0 ]; then
        exit 1
    fi
}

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
(
    make install || checkAndExit 
    make test-integration-devfile || checkAndExit
    make test-integration || checkAndExit
    make test-operator-hub || checkAndExit
    make test-cmd-login-logout || checkAndExit
    make test-cmd-project || checkAndExit
    make test-e2e-devfile || checkAndExit
) |& tee "/tmp/${LOGFILE}"

echo ${PIPESTATUS[0]} >"/tmp/${BUILD_NUMBER}-exit_status"

cleanup
