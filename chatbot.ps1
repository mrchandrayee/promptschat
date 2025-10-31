# Interactive Chatbot with Multiple Prompts
param(
    [string]$Model = "llama3.2:1b"
)

$promptsDir = $PSScriptRoot

# Available prompt directories
$promptDirs = @{
    "1" = @{
        Name = "Anthropic - Claude Code 2.0"
        Path = Join-Path $promptsDir "Anthropic\Claude Code 2.0.txt"
    }
    "2" = @{
        Name = "Anthropic - Sonnet 4.5"
        Path = Join-Path $promptsDir "Anthropic\Sonnet 4.5 Prompt.txt"
    }
    "3" = @{
        Name = "Claude Code System"
        Path = Join-Path $promptsDir "Claude Code\claude-code-system-prompt.txt"
    }
    "4" = @{
        Name = "Kiro - Mode Classifier"
        Path = Join-Path $promptsDir "Kiro\Mode_Clasifier_Prompt.txt"
    }
    "5" = @{
        Name = "Kiro - Spec"
        Path = Join-Path $promptsDir "Kiro\Spec_Prompt.txt"
    }
    "6" = @{
        Name = "Kiro - Vibe"
        Path = Join-Path $promptsDir "Kiro\Vibe_Prompt.txt"
    }
    "7" = @{
        Name = "VSCode Agent"
        Path = Join-Path $promptsDir "VSCode Agent\Prompt.txt"
    }
}

function Show-Menu {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "     AI Chatbot - Prompt Selector" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Available Prompts:" -ForegroundColor Yellow
    foreach ($key in $promptDirs.Keys | Sort-Object) {
        Write-Host "  [$key] $($promptDirs[$key].Name)" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "  [Q] Quit" -ForegroundColor Red
    Write-Host ""
}

function Get-SystemPrompt {
    param([string]$PromptPath)
    
    if (Test-Path $PromptPath) {
        return Get-Content $PromptPath -Raw
    } else {
        Write-Host "Warning: Prompt file not found at $PromptPath" -ForegroundColor Yellow
        return "You are a helpful AI assistant."
    }
}

function Send-ChatMessage {
    param(
        [string]$SystemPrompt,
        [string]$UserMessage,
        [string]$Model
    )
    
    $body = @{
        model = $Model
        prompt = $UserMessage
        system = $SystemPrompt
        stream = $false
    } | ConvertTo-Json -Depth 10
    
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:11434/api/generate" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop
        return $response.response
    } catch {
        Write-Host "Error communicating with Ollama: $_" -ForegroundColor Red
        return $null
    }
}

function Start-ChatSession {
    param(
        [string]$PromptName,
        [string]$SystemPrompt,
        [string]$Model
    )
    
    Clear-Host
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  Chat Session: $PromptName" -ForegroundColor Cyan
    Write-Host "  Model: $Model" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Type your message and press Enter. Type 'exit' to return to menu." -ForegroundColor Yellow
    Write-Host ""
    
    while ($true) {
        Write-Host "You: " -NoNewline -ForegroundColor Green
        $userInput = Read-Host
        
        if ($userInput -eq "exit" -or $userInput -eq "quit") {
            break
        }
        
        if ([string]::IsNullOrWhiteSpace($userInput)) {
            continue
        }
        
        Write-Host ""
        Write-Host "AI: " -ForegroundColor Cyan
        $response = Send-ChatMessage -SystemPrompt $SystemPrompt -UserMessage $userInput -Model $Model
        
        if ($response) {
            Write-Host $response -ForegroundColor White
            Write-Host ""
        }
    }
}

# Main program loop
Clear-Host
Write-Host "Starting Ollama Chatbot..." -ForegroundColor Cyan
Write-Host "Checking Ollama connection..." -ForegroundColor Yellow

try {
    $testConnection = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -Method Get -TimeoutSec 5
    Write-Host "Connected to Ollama successfully!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "Error: Cannot connect to Ollama at http://localhost:11434" -ForegroundColor Red
    Write-Host "Please make sure Ollama is running with: docker-compose up" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

while ($true) {
    Show-Menu
    Write-Host "Select a prompt (1-7) or Q to quit: " -NoNewline -ForegroundColor Yellow
    $selection = Read-Host
    
    if ($selection -eq "Q" -or $selection -eq "q") {
        Write-Host ""
        Write-Host "Goodbye!" -ForegroundColor Cyan
        break
    }
    
    if ($promptDirs.ContainsKey($selection)) {
        $selectedPrompt = $promptDirs[$selection]
        $systemPrompt = Get-SystemPrompt -PromptPath $selectedPrompt.Path
        
        Start-ChatSession -PromptName $selectedPrompt.Name -SystemPrompt $systemPrompt -Model $Model
        
        Clear-Host
    } else {
        Write-Host "Invalid selection. Please try again." -ForegroundColor Red
        Write-Host ""
        Start-Sleep -Seconds 1
    }
}
