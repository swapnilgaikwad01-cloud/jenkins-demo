@Library('jenkins-shared-lib') _

pipeline {
    agent { label 'devops-slave' }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        APP_NAME = "demo-app"
        AWS_REGION = "us-east-1"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        ECR_REPO = "demo-app-repo"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Versioning') {
            steps {
                script {
                    sh 'bash scripts/version.sh'
                }
            }
        }

        stage('Build') {
            steps {
                retry(2) {
                    buildStage()
                }
            }
        }

        stage('Test') {
            steps {
                retry(2) {
                    testStage()
                }
            }
        }

        stage('Code Quality') {
            steps {
                sonarScan()
            }
        }

        stage('Security Scan') {
            steps {
                trivyScan()
            }
        }

        stage('Docker Build & Push (ECR)') {
            steps {
                script {
                    withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                        credentialsId: 'aws-creds']]) {

                        sh '''
                        aws ecr get-login-password --region $AWS_REGION \
                        | docker login --username AWS --password-stdin \
                        $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

                        docker build -t $ECR_REPO:$IMAGE_TAG .

                        docker tag $ECR_REPO:$IMAGE_TAG \
                        $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:$IMAGE_TAG

                        docker push \
                        $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:$IMAGE_TAG
                        '''
                    }
                }
            }
        }

        stage('Package') {
            steps {
                sh 'bash scripts/package.sh'
            }
        }

        stage('Archive') {
            steps {
                archiveArtifacts artifacts: '**/*.tar', fingerprint: true
            }
        }
    }

    post {
        success { echo "SUCCESS ✅" }
        failure { echo "FAILED ❌" }
        always { cleanWs() }
    }
}