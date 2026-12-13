pipeline {
    agent {
        label 'sp23-bcs-034-linux'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        RECEIVER_URL = 'http://host.docker.internal:5001/report'
        GITHUB_REPOSITORY = 'sp23-bcs-034/assignment-submission-portal'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Environment Check') {
            steps {
                sh '''
                    echo "Job: ${JOB_NAME}"
                    echo "Build: ${BUILD_NUMBER}"
                    echo "Agent: ${NODE_NAME}"
                    node --version
                    npm --version
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
            }
        }

        stage('Test') {
            steps {
                script {
                    try {
                        sh 'npm test'
                    } catch (err) {
                        env.TEST_FAILED = 'true'
                        echo "Tests failed: ${err}"
                    }
                }
            }
        }

        stage('Generate Report') {
            steps {
                sh 'SEND_REPORT=false node scripts/format-report.js'
            }
        }

        stage('Archive Artifacts') {
            steps {
                archiveArtifacts(
                    artifacts: 'test-results.json,test-report.json',
                    allowEmptyArchive: false
                )
            }
        }

        stage('Send Report') {
            steps {
                sh 'node scripts/format-report.js'
            }
        }
    }

    post {
        always {
            script {
                if (env.TEST_FAILED == 'true') {
                    error('One or more automated tests failed.')
                }
            }
        }
    }
}
