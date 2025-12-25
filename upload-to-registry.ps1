# Script to upload Docker image to registry via SSH
# Fill in your SSH credentials below

$SSH_USER = "root"  # Replace with your SSH username
$SSH_HOST = "89.111.153.128"
$SSH_PORT = "22"  # Change if using non-standard port
$TAR_FILE = "fastapi-test-app.tar"
$REMOTE_PATH = "/tmp/$TAR_FILE"
# Version is read from env.txt or environment variable APP_VERSION
$APP_VERSION = if ($env:APP_VERSION) { $env:APP_VERSION } else { (Get-Content env.txt | Select-String "APP_VERSION=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value }) }
$IMAGE_TAG = "fastapi-test-app:$APP_VERSION"
$REGISTRY = "89.111.153.128:443"

Write-Host "=== Step 1: Copy image to server ==="
Write-Host "Running: scp -P $SSH_PORT $TAR_FILE ${SSH_USER}@${SSH_HOST}:$REMOTE_PATH"
Write-Host ""

scp -P $SSH_PORT $TAR_FILE "${SSH_USER}@${SSH_HOST}:$REMOTE_PATH"

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to copy file to server" -ForegroundColor Red
    exit 1
}

Write-Host "`n=== Step 2: Load and push image on server ===" -ForegroundColor Green
Write-Host "Connecting to server and executing commands..."
Write-Host ""

# Use array of commands to avoid Windows line ending issues
$commands = @(
    "echo 'Loading Docker image...'",
    "docker load -i $REMOTE_PATH",
    "echo 'Tagging image for registry...'",
    "docker tag $IMAGE_TAG $REGISTRY/$IMAGE_TAG",
    "echo 'Pushing to registry...'",
    "docker push $REGISTRY/$IMAGE_TAG",
    "echo 'Cleaning up...'",
    "rm $REMOTE_PATH",
    "echo 'Done!'"
)

# Join commands with semicolon and execute via bash -c
$commandString = $commands -join '; '
ssh -p $SSH_PORT "${SSH_USER}@${SSH_HOST}" "bash -c '$commandString'"

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n=== SUCCESS ===" -ForegroundColor Green
    Write-Host "Image successfully uploaded to registry!"
    Write-Host "Image: $REGISTRY/$IMAGE_TAG"
} else {
    Write-Host "`nError occurred during remote execution" -ForegroundColor Red
}

