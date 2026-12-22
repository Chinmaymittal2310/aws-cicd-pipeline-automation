
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'aws-cicd-pipeline-automation'
        CONTAINER_NAME = 'portfolio-test'
        DEPLOY_CONTAINER = 'portfolio-deploy'
        DEPLOY_PORT = '8084'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                echo 'Source code downloaded successfully'
            }
        }

        // Save the currently deployed image before building a new one
        stage('Prepare Rollback') {
            steps {
                echo 'Saving the currently deployed image...'

                bat '''
                    powershell -NoProfile -Command "$imageId = docker inspect --format '{{.Image}}' '%DEPLOY_CONTAINER%' 2>$null; if ($LASTEXITCODE -eq 0 -and $imageId) { docker tag $imageId '%IMAGE_NAME%:rollback'; if ($LASTEXITCODE -ne 0) { exit 1 }; Write-Host 'Previous deployment image saved.' } else { docker image rm '%IMAGE_NAME%:rollback' 2>$null | Out-Null; Write-Host 'No previous deployment found.' }"
                '''
            }
        }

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

        stage('Test Docker Image') {
            steps {
                bat '''
                    docker rm -f %CONTAINER_NAME% 2>nul
                    docker run -d --name %CONTAINER_NAME% -p 8081:80 %IMAGE_NAME%
                    if errorlevel 1 exit /b 1
                '''

                bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'

                bat 'curl.exe --fail http://localhost:8081'

                echo 'Docker image testing successful'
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

                        if errorlevel 1 exit /b 1

                        docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:build-%BUILD_NUMBER%
                        if errorlevel 1 exit /b 1

                        docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest
                        if errorlevel 1 exit /b 1

                        docker logout
                    '''
                }

                echo 'Docker images pushed successfully'
            }
        }

        // Deploy the new image and restore the old one if deployment fails
        stage('Deploy Application') {
            steps {
                script {
                    echo 'Starting local deployment...'

                    def deployStatus = bat(
                        returnStatus: true,
                        script: '''
                            docker rm -f %DEPLOY_CONTAINER% 2>nul

                            docker run -d --restart unless-stopped --name %DEPLOY_CONTAINER% -p %DEPLOY_PORT%:80 %IMAGE_NAME%

                            if errorlevel 1 exit /b 1

                            powershell -NoProfile -Command "Start-Sleep -Seconds 5"

                            curl.exe --fail http://localhost:%DEPLOY_PORT%/this-page-does-not-exist
                        '''
                    )

                    if (deployStatus != 0) {

                        echo 'New deployment failed. Starting rollback...'

                        def rollbackAvailable = bat(
                            returnStatus: true,
                            script: 'docker image inspect %IMAGE_NAME%:rollback >nul 2>&1'
                        )

                        if (rollbackAvailable == 0) {

                            bat '''
                                docker rm -f %DEPLOY_CONTAINER% 2>nul

                                docker run -d --restart unless-stopped --name %DEPLOY_CONTAINER% -p %DEPLOY_PORT%:80 %IMAGE_NAME%:rollback

                                if errorlevel 1 exit /b 1
                            '''

                            bat 'powershell -NoProfile -Command "Start-Sleep -Seconds 5"'

                            def rollbackStatus = bat(
                                returnStatus: true,
                                script: 'curl.exe --fail http://localhost:%DEPLOY_PORT%'
                            )

                            if (rollbackStatus == 0) {
                                echo 'ROLLBACK SUCCESSFUL: Previous application restored.'
                                error('New deployment failed. Previous version has been restored.')
                            } else {
                                error('CRITICAL: New deployment failed and rollback health check also failed.')
                            }

                        } else {
                            error('Deployment failed. No previous image is available for rollback.')
                        }
                    }

                    echo 'Application deployed and health check passed!'
                }
            }
        }

        stage('Build Complete') {
            steps {
                echo 'All CI/CD stages completed successfully!'
            }
        }
    }

    post {
        always {
            echo 'Cleaning up test container...'
            bat 'docker rm -f %CONTAINER_NAME% 2>nul'
        }

        success {
            echo 'SUCCESS: CI/CD pipeline completed!'
            echo 'Application URL: http://localhost:8084'
        }

        failure {
            echo 'FAILURE: Pipeline execution failed.'
            echo 'Check Jenkins Console Output.'
        }
    }
}
