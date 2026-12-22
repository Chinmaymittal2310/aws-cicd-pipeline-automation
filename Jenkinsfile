
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'aws-cicd-pipeline-automation'
        CONTAINER_NAME = 'portfolio-test'
        DEPLOY_CONTAINER = 'portfolio-deploy'
        DEPLOY_PORT = '8084'
    }

    stages {

        // 1. Checkout source code from GitHub
        stage('Checkout') {
            steps {
                checkout scm
                echo 'Source code downloaded successfully'
            }
        }

        // 2. Build Docker image
        stage('Build Docker Image') {
            steps {
                bat 'docker build -t %IMAGE_NAME% .'
                echo 'Docker image built successfully'
            }
        }
        stage('Security Scan') {
            steps {
                echo 'Scanning Docker image for vulnerabilities...'
                bat '"C:\\Users\\tempadmin\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe" image --exit-code 1 --severity HIGH,CRITICAL %IMAGE_NAME%'
                echo 'Security scan completed successfully'
            }
        }
        // 3. Test Docker container
        stage('Test Docker Image') {
            steps {
                bat '''
                    docker rm -f %CONTAINER_NAME% 2>nul || exit /b 0
                    docker run -d --name %CONTAINER_NAME% -p 8081:80 %IMAGE_NAME%
                '''

                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'

                bat 'curl.exe --fail http://localhost:8081'

                echo 'Docker image testing successful'
            }
        }

        // 4. Push versioned images to Docker Hub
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

        // 5. Deploy application locally
        stage('Deploy Application') {
            steps {
                echo 'Starting local deployment...'

                bat '''
                    docker rm -f %DEPLOY_CONTAINER% 2>nul || exit /b 0

                    docker run -d --restart unless-stopped --name %DEPLOY_CONTAINER% -p %DEPLOY_PORT%:80 %IMAGE_NAME%
                '''

                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'

                bat 'curl.exe --fail http://localhost:%DEPLOY_PORT%'

                echo 'Application deployed successfully'
            }
        }

        // 6. Pipeline completion
        stage('Build Complete') {
            steps {
                echo 'All CI/CD stages completed successfully!'
            }
        }
    }

    post {
        always {
            echo 'Cleaning up test container...'
            bat 'docker rm -f %CONTAINER_NAME% 2>nul || exit /b 0'
        }

        success {
            echo 'SUCCESS: CI/CD pipeline completed!'
            echo 'Application URL: http://localhost:8084'
        }

        failure {
            echo 'FAILURE: Pipeline execution failed.'
            echo 'Please check Jenkins Console Output.'
        }
    }
}
