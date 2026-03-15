# نفّذ هذا السكربت بعد إنشاء المستودع على GitHub
# عدّل السطر التالي برابط المستودع الفعلي
$repoUrl = "https://github.com/ispada88-op/flutter-subscription-app.git"

Set-Location $PSScriptRoot
git remote set-url origin $repoUrl
git push -u origin master
Write-Host "`nإذا فشل الدفع: تأكد أن المستودع موجود على GitHub وأن الرابط صحيح."
