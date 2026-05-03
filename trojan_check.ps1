# trojan_check.ps1
# 13/04/2026 - 10:40 
# Yuri
# Mais informações:
# https://www.tecmundo.com.br/seguranca/412315-cpu-z-e-hwmonitor-foram-infectados-com-virus-apos-invasao-criminosa.htm

# Caminho do executável (ajuste conforme necessário)
$files = @(
    "C:\Program Files\CPUID\CPU-Z\cpuz.exe",
    "C:\Program Files\CPUID\HWMonitor\HWMonitor.exe"
)

# Hashes oficiais conhecidos (EXEMPLO — você precisa atualizar com hashes reais!)
$knownHashes = @{
    "cpuz.exe"      = "b0d40b5eb26f053bcab2a10c86acd18862e8c3ed1fb715280ae15b1b5c2b652c" # hash da sua versão aqui
    "HWMonitor.exe" = "733fb0e27b1d5f39723984f12da81932986574391906c04a9052d584ec5bcef4" # hash da sua versão aqui
}

foreach ($file in $files) {
    if (Test-Path $file) {
        Write-Host "==============================="
        Write-Host "Analisando: $file"

        # Nome do arquivo
        $name = Split-Path $file -Leaf

        # Tamanho
        $size = (Get-Item $file).Length
        Write-Host "Tamanho: $size bytes"

        # Data de modificação
        $modDate = (Get-Item $file).LastWriteTime
        Write-Host "Modificado em: $modDate"

        # Hash SHA256
        $hash = (Get-FileHash $file -Algorithm SHA256).Hash
        Write-Host "SHA256: $hash"

        # Comparação com hash conhecido
        if ($knownHashes.ContainsKey($name)) {
            if ($hash -eq $knownHashes[$name]) {
                Write-Host "Hash confere com versão oficial"
            } else {
                Write-Host "Hash DIFERENTE — possível comprometimento!"
            }
        } else {
            Write-Host "Hash oficial não definido para comparação"
        }

        # Verificação de assinatura digital
        $signature = Get-AuthenticodeSignature $file
        Write-Host "Assinatura: $($signature.Status)"

        if ($signature.Status -ne "Valid") {
            Write-Host "Assinatura inválida ou ausente!"
        }

    } else {
        Write-Host "Arquivo não encontrado: $file"
    }
}