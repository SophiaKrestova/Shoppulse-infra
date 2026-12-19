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
                sh 'hadolint Dockerfile'
      }
    }
    }
}