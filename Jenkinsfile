pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        REGISTRY = 'localhost:5000'
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    env.TAG = sh(script: 'git rev-parse --short=12 HEAD', returnStdout: true).trim()
                }
                echo "Image tag: ${TAG}"
            }
        }

        stage('Validate compose') {
            steps {
                sh 'bash ci/validate-compose.sh'
            }
        }

        stage('Lint') {
            steps {
                sh 'bash ci/lint-dockerfiles.sh'
            }
        }

        stage('Build') {
            failFast true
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
        }

        stage('Push') {
            steps {
                sh 'bash ci/push-images.sh'
            }
        }
    }

    post {
        always {
            sh 'docker image prune -f'
        }
    }
}
