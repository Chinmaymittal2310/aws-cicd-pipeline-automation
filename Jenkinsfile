
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                echo 'Source code downloaded successfully'
            }
        }

        stage('Build Docker Image') {
            steps {
                bat 'docker build -t aws-cicd-pipeline-automation .'
            }
        }

        stage('Test Docker Image') {
            steps {
                bat 'docker run -d --name portfolio-test -p 8081:80 aws-cicd-pipeline-automation'
                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'
                bat 'curl.exe --fail http://localhost:8081'
            }
        }

        stage('Build Complete') {
            steps {
                echo 'Docker build and webpage test completed successfully!'
            }
        }
    }

    post {
        always {
            bat 'docker rm -f portfolio-test || exit /b 0'
        }
    }
}

