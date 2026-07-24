param(
  [Parameter(Mandatory=$true)]
  [string]$ApiBaseUrl
)

Set-Location $PSScriptRoot
flutter pub get
flutter build web --release --dart-define=API_BASE_URL=$ApiBaseUrl
npx vercel deploy .\build\web --prod --yes
