pipeline {
    agent any

    triggers {
    pollSCM('H/2 * * * *')
}
    
    stages {
        stage('Check') {
            steps {
                sh 'ls -la repo/shoppulse'
                sh 'docker version'
            }
        }
        stage('Lint') {
            steps {
                checkout scm
                sh 'docker run --rm -i hadolint/hadolint < repo/shoppulse/api/Dockerfile'
                sh 'docker run --rm -i hadolint/hadolint < repo/shoppulse/frontend/Dockerfile'
                sh 'docker run --rm -i hadolint/hadolint < repo/shoppulse/worker/Dockerfile'
      }
    }
        stage('Build') {
            failFast true
            parallel  {
                stage("api"){
                    steps {sh 'docker build -t shoppulse-api:${BUILD_NUMBER} repo/shoppulse/api'}
                }
                stage("worker"){
                    steps {sh 'docker build -t shoppulse-api:${BUILD_NUMBER} repo/shoppulse/worker'}
                }
                stage("frontend"){
                    steps {sh 'docker build -t shoppulse-api:${BUILD_NUMBER} repo/shoppulse/frontend'}
                }
            }
    //         steps {
    //             sh 'docker build -t shoppulse-api:${BUILD_NUMBER} repo/shoppulse/api'
    //             // sh 'docker build -t shoppulse-frontend:${BUILD_NUMBER} repo/shoppulse/frontend'
    //             // sh 'docker build -t shoppulse-worker:${BUILD_NUMBER} repo/shoppulse/worker'
    // }
}
    }
}