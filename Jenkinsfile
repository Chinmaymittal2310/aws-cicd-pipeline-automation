
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'
                sh 'docker build -t aws-cicd-app:${BUILD_NUMBER} .'
            }
        }

        stage('Test Docker Image') {
            steps {
                echo 'Testing Docker image...'
                sh '''
                    docker run -d --name test-app -p 8081:80 aws-cicd-app:${BUILD_NUMBER}
                    sleep 5
                    curl --fail http://localhost:8081
                    docker stop test-app
                    docker rm test-app
                '''
            }
        }

        stage('Build Complete') {
            steps {
                echo 'Docker build and testing completed successfully!'
            }
        }
    }

    post {
        always {
            sh 'docker rm -f test-app || true'
            echo 'Pipeline execution finished.'
        }
    }
}
