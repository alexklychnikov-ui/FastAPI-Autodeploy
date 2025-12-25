# Script to save Docker image to file
# Version is read from env.txt or environment variable APP_VERSION
$APP_VERSION = if ($env:APP_VERSION) { $env:APP_VERSION } else { (Get-Content env.txt | Select-String "APP_VERSION=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value }) }
$IMAGE_NAME = "fastapi-test-app:$APP_VERSION"
$REGISTRY = "89.111.153.128:443"
$FULL_NAME = "$REGISTRY/$IMAGE_NAME"

Write-Host "Saving image to file..."
docker save $FULL_NAME -o fastapi-test-app.tar

if ($LASTEXITCODE -eq 0) {
    Write-Host "`nImage saved successfully: fastapi-test-app.tar"
    Write-Host "File size:"
    Get-Item fastapi-test-app.tar | Select-Object Name, @{Name="Size(MB)";Expression={[math]::Round($_.Length/1MB,2)}}
    
    Write-Host "`n=== Upload options ==="
    Write-Host "1. Copy to registry server and load:"
    Write-Host "   scp fastapi-test-app.tar user@89.111.153.128:/tmp/"
    Write-Host "   ssh user@89.111.153.128 'docker load -i /tmp/fastapi-test-app.tar'"
    Write-Host ""
    Write-Host "2. Or try push again after fixing Docker proxy settings"
} else {
    Write-Host "Error saving image"
}
