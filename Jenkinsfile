pipeline {
    agent any
    stages {
        stage('Check') {
            steps {
                sh 'ls -la repo/shoppulse'
                sh 'docker version'
            }
        }
    }
}