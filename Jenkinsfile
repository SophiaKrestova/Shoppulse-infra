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
    }
}