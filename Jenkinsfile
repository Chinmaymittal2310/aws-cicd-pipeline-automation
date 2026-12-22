pipeline {
    agent any

    environment {
        IMAGE_NAME = 'aws-cicd-pipeline-automation'
        CONTAINER_NAME = 'portfolio-test'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                echo 'Source code downloaded successfully'
            }
        }

        stage('Build Docker Image') {
            steps {
                bat 'docker build -t %IMAGE_NAME% .'
                echo 'Docker image built successfully'
            }
        }

        stage('Test Docker Image') {
            steps {
                bat 'docker run -d --name %CONTAINER_NAME% -p 8081:80 %IMAGE_NAME%'
                
                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'

                bat 'curl.exe --fail http://localhost:8081'

                echo 'Docker container test successful'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_PASSWORD'
                    )
                ]) {
                    bat '''
                        docker tag %IMAGE_NAME% %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest

                        docker tag %IMAGE_NAME% %DOCKERHUB_USERNAME%/%IMAGE_NAME%:build-%BUILD_NUMBER%

                        powershell -NoProfile -Command "$env:DOCKERHUB_PASSWORD | docker login --username $env:DOCKERHUB_USERNAME --password-stdin"

                        docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:build-%BUILD_NUMBER%

                        docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest

                        docker logout
                    '''
                }

                echo 'Docker images pushed successfully'
            }
        }

        stage('Build Complete') {
            steps {
                echo 'CI/CD pipeline completed successfully!'
            }
        }
    }

    post {
        always {
            bat 'docker rm -f %CONTAINER_NAME% 2>nul || exit /b 0'
        }

        success {
            echo 'Pipeline executed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}
