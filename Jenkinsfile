pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    stages {
        stage('Lint') {
            steps {
                sh 'bash ci/lint-dockerfiles.sh'
            }
        }

        stage('Build') {
            parallel {
                stage('api') {
                    steps { sh 'bash ci/build.sh api' }
                }
                stage('worker') {
                    steps { sh 'bash ci/build.sh worker' }
                }
                stage('frontend') {
                    steps { sh 'bash ci/build.sh frontend' }
                }
            }
        }

        stage('Scan') {
            steps {
                sh 'bash ci/scan.sh'
            }
            post {
                always {
                    archiveArtifacts artifacts: 'reports/*.txt', allowEmptyArchive: true
                }
            }
        }

        stage('Push') {
            steps {
                sh 'bash ci/push-images.sh'
            }
        }
    }
}
