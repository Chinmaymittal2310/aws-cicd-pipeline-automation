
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
                        docker tag aws-cicd-pipeline-automation %DOCKERHUB_USERNAME%/aws-cicd-pipeline-automation:latest

                        docker tag aws-cicd-pipeline-automation %DOCKERHUB_USERNAME%/aws-cicd-pipeline-automation:build-%BUILD_NUMBER%

                        powershell -NoProfile -Command "$env:DOCKERHUB_PASSWORD | docker login --username $env:DOCKERHUB_USERNAME --password-stdin"

                        docker push %DOCKERHUB_USERNAME%/aws-cicd-pipeline-automation:latest

                        docker push %DOCKERHUB_USERNAME%/aws-cicd-pipeline-automation:build-%BUILD_NUMBER%

                        docker logout
                    '''
                }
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

