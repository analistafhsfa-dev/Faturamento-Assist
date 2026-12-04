$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
# ============================================================
# SISGOV Assist 1.1
# ============================================================
$script:LogDirectory = Join-Path $env:LOCALAPPDATA 'SISGOV Assist\Logs'
$script:LogFile = Join-Path $script:LogDirectory ("SISGOV Assist_{0}.log" -f (Get-Date -Format 'yyyyMMdd'))
$script:LogEntries = New-Object 'System.Collections.ObjectModel.ObservableCollection[string]'
$script:LogWindow = $null
$script:LogList = $null
#Funcao log
function Write-AppLog {
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO','OK','WARN','ERROR')][string]$Level = 'INFO'
    )
    try {
        if (-not (Test-Path $script:LogDirectory)) {
            New-Item -Path $script:LogDirectory -ItemType Directory -Force | Out-Null
        }
        $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'), $Level, $Message
        Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8
        if ($script:LogEntries) {
            $script:LogEntries.Add($line)
            if ($script:LogList -and $script:LogList.Items.Count -gt 0) {
                $script:LogList.ScrollIntoView($script:LogList.Items[$script:LogList.Items.Count - 1])
            }
        }
    }
    catch {
        # Evita que uma falha no próprio sistema de log interrompa a interface.
    }
}
#
function Invoke-LoggedAction {
    param(
        [Parameter(Mandatory)][string]$FunctionName,
        [Parameter(Mandatory)][scriptblock]$Action
    )
    Write-AppLog "Iniciando função: $FunctionName"
    try {
        & $Action
        Write-AppLog "Conclusão da função: $FunctionName" 'OK'
    }
    catch {
        Write-AppLog ("Erro na função {0}: {1}" -f $FunctionName, $_.Exception.Message) 'ERROR'
        [System.Windows.MessageBox]::Show(
            $_.Exception.Message, 'Erro - SISGOV Assist',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Error
        ) | Out-Null
    }
}
Write-AppLog 'Inicialização do SISGOV Assist'
# Interface principal
[xml]$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="SISGOV Assist"
        Width="500" Height="600" MinWidth="500" MinHeight="600"
        ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        Background="#F1F4F8" FontFamily="Segoe UI">
    <Window.Resources>
        <Style TargetType="{x:Type Button}">
            <Setter Property="Height" Value="38"/>
            <Setter Property="Margin" Value="4"/>
            <Setter Property="Padding" Value="10,5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Background" Value="#DDE3EA"/>
            <Setter Property="Foreground" Value="#26364A"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="{x:Type Button}">
                        <Border x:Name="Borda" CornerRadius="9"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Borda" Property="Opacity" Value="0.84"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Borda" Property="Opacity" Value="0.68"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Borda" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- Cabeçalho e botões superiores -->
        <Grid Grid.Row="0" Margin="0,0,0,14">
            <Border Background="#F5F8FC" CornerRadius="9" Padding="14">
                <StackPanel>
                    <TextBlock Text="🔧 SISGOV Assist" FontSize="24" FontWeight="Bold" Foreground="#26364A"/>
                    <TextBlock Text="Central de ferramentas" FontSize="11" Foreground="#778395"/>
                </StackPanel>
            </Border>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Top">
                <Button x:Name="BtnSobre" Content="ⓘ" FontSize="14" Width="32" Height="32"
                        Margin="0,20,5,0" ToolTip="Sobre"/>
                <Button x:Name="BtnAjuda" Content="?" FontSize="16" Width="32" Height="32"
                        Margin="0,20,5,0" ToolTip="Como usar"/>
                <Button x:Name="BtnConfig" Content="≡" FontSize="18" Width="32" Height="32"
                        Margin="0,20,0,0" ToolTip="Configurações"/>
            </StackPanel>
        </Grid>

        <!-- Cinco botões centrais: os eventos/funções serão adicionados posteriormente -->
        <Border Grid.Row="1" Background="White" CornerRadius="10"
                BorderBrush="#E1E6ED" BorderThickness="1" Padding="16" Margin="0,0,0,12">
            <StackPanel VerticalAlignment="Center">
                <TextBlock Text="FERRAMENTAS" FontSize="11" FontWeight="Bold"
                           Foreground="#778395" Margin="4,0,4,8"/>
                <Button x:Name="BtnFerramenta1" Content="PRODABEL UCC" Height="48"
                        Background="#087F91" Foreground="White"/>
                <Button x:Name="BtnFerramenta2" Content="FERRAMENTA 02" Height="48"/>
                <Button x:Name="BtnFerramenta3" Content="FERRAMENTA 03" Height="48"/>
                <Button x:Name="BtnFerramenta4" Content="FERRAMENTA 04" Height="48"/>
                <Button x:Name="BtnFerramenta5" Content="FERRAMENTA 05" Height="48"/>
            </StackPanel>
        </Border>

        <!-- Rodapé -->
        <Grid Grid.Row="2">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBlock Text="SISGOV Assist" VerticalAlignment="Center"
                       Foreground="#8792A1" FontSize="10" Margin="3,0"/>
            <Button x:Name="BtnLog" Grid.Column="1" Content="LOG" Width="58" Height="27"
                    FontSize="10" Margin="0" Padding="6,2"
                    Background="#26364A" Foreground="White" ToolTip="Visualizar registro de execução"/>
        </Grid>
    </Grid>
</Window>
'@

$Reader = New-Object System.Xml.XmlNodeReader($Xaml)
$Window = [Windows.Markup.XamlReader]::Load($Reader)

$script:BtnSobre = $Window.FindName('BtnSobre')
$script:BtnAjuda = $Window.FindName('BtnAjuda')
$script:BtnConfig = $Window.FindName('BtnConfig')
$script:BtnLog = $Window.FindName('BtnLog')
$script:BtnFerramenta1 = $Window.FindName('BtnFerramenta1')
$script:HelpWindow = $null

function Show-AboutWindow {
    Invoke-LoggedAction -FunctionName 'Show-AboutWindow' -Action {
        [xml]$AboutXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Sobre" Width="350" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
    <Grid Margin="14">
        <Border x:Name="Cartao" Background="#F1F4F8" CornerRadius="14"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="22">
            <Border.Effect>
                <DropShadowEffect BlurRadius="14" ShadowDepth="2" Opacity="0.30"/>
            </Border.Effect>
            <StackPanel>
                <TextBlock Text="🔧 SISGOV Assist" FontSize="24" FontWeight="Bold"
                           Foreground="#26364A" HorizontalAlignment="Center"/>
                <TextBlock Text="SOBRE" FontSize="11" Foreground="#778395"
                           HorizontalAlignment="Center" Margin="0,0,0,14"/>
                <Border Background="White" CornerRadius="8" Padding="14" Margin="0,0,0,16">
                    <StackPanel>
                        <TextBlock Text="Desenvolvido por Guilherme Augusto" FontSize="13"
                                   Foreground="#26364A" TextAlignment="Center"
                                   TextWrapping="Wrap" Margin="0,0,0,6"/>
                        <TextBlock x:Name="TxtVersao" Text="Versão 1.1" FontSize="13"
                                   FontWeight="SemiBold" Foreground="#087F91"
                                   TextAlignment="Center" Margin="0,0,0,6"/>
                        <TextBlock Text="PowerShell + WPF" FontSize="12"
                                   Foreground="#647184" TextAlignment="Center"/>
                    </StackPanel>
                </Border>
                <Button x:Name="BtnFechar" Content="FECHAR"
                        Background="#087F91" Foreground="White"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
        $reader = New-Object System.Xml.XmlNodeReader($AboutXaml)
        $about = [Windows.Markup.XamlReader]::Load($reader)
        $about.Owner = $Window
        $about.FindName('BtnFechar').Add_Click({ $about.Close() })
        $about.FindName('Cartao').Add_MouseLeftButtonDown({ $about.DragMove() })
        $about.Add_KeyDown({
            param($sender, $e)
            if ($e.Key -eq [System.Windows.Input.Key]::Escape) { $sender.Close() }
        })

        # Efeito de cores animadas na versão, mantido do botão Sobre original.
        $random = New-Object System.Random
        $brush = New-Object System.Windows.Media.SolidColorBrush(
            [System.Windows.Media.Color]::FromRgb(8,127,145))
        $versionText = $about.FindName('TxtVersao')
        $versionText.Foreground = $brush
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(900)
        $timer.Add_Tick({
            $h = $random.Next(0,360); $sat = 0.85; $val = 0.75
            $c = $val * $sat
            $x = $c * (1 - [math]::Abs((($h / 60) % 2) - 1))
            $m = $val - $c
            switch ([int][math]::Floor($h / 60)) {
                0 { $r=$c; $g=$x; $b=0 }
                1 { $r=$x; $g=$c; $b=0 }
                2 { $r=0; $g=$c; $b=$x }
                3 { $r=0; $g=$x; $b=$c }
                4 { $r=$x; $g=0; $b=$c }
                default { $r=$c; $g=0; $b=$x }
            }
            $color = [System.Windows.Media.Color]::FromRgb(
                [byte](($r+$m)*255), [byte](($g+$m)*255), [byte](($b+$m)*255))
            $animation = New-Object System.Windows.Media.Animation.ColorAnimation
            $animation.To = $color
            $animation.Duration = [TimeSpan]::FromMilliseconds(600)
            $brush.BeginAnimation([System.Windows.Media.SolidColorBrush]::ColorProperty, $animation)
        })
        $timer.Start()
        $about.Add_Closed({ $timer.Stop() })
        Write-AppLog 'Janela Sobre aberta.' 'OK'
        $null = $about.ShowDialog()
        Write-AppLog 'Janela Sobre fechada.'
    }
}

function Show-HelpWindow {
    Invoke-LoggedAction -FunctionName 'Show-HelpWindow' -Action {
        if ($script:HelpWindow -and $script:HelpWindow.IsVisible) {
            $script:HelpWindow.Activate()
            return
        }
        [xml]$HelpXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Ajuda" Width="390" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
    <Grid Margin="14">
        <Border x:Name="CartaoAjuda" Background="#F1F4F8" CornerRadius="14"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <StackPanel>
                <TextBlock Text="COMO USAR" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,12"/>
                <TextBlock Text="A ferramenta PRODABEL UCC copia os arquivos para a unidade C: da máquina informada e cria o atalho Prodabel na área de trabalho pública. Use CONFIGURAÇÕES para inserir futuramente suas opções. O botão LOG exibe os registros de execução, conclusões e erros."
                           TextWrapping="Wrap" Foreground="#647184" FontSize="12"
                           Margin="0,0,0,16"/>
                <Button x:Name="BtnFecharAjuda" Content="FECHAR"
                        Background="#087F91" Foreground="White"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
        $reader = New-Object System.Xml.XmlNodeReader($HelpXaml)
        $script:HelpWindow = [Windows.Markup.XamlReader]::Load($reader)
        $script:HelpWindow.Owner = $Window
        $script:HelpWindow.FindName('BtnFecharAjuda').Add_Click({ $script:HelpWindow.Close() })
        $script:HelpWindow.FindName('CartaoAjuda').Add_MouseLeftButtonDown({ $script:HelpWindow.DragMove() })
        $script:HelpWindow.Add_Closed({ $script:HelpWindow = $null })
        Write-AppLog 'Janela Ajuda aberta.' 'OK'
        $null = $script:HelpWindow.ShowDialog()
        Write-AppLog 'Janela Ajuda fechada.'
    }
}

function Show-LogWindow {
    Invoke-LoggedAction -FunctionName 'Show-LogWindow' -Action {
        if ($script:LogWindow -and $script:LogWindow.IsVisible) {
            $script:LogWindow.Activate()
            return
        }
        [xml]$LogXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="LOG" Width="720" Height="440" MinWidth="560" MinHeight="300"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="CanResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Consolas">
    <Grid Margin="12">
        <Border x:Name="CartaoLog" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="14">
            <Border.Effect>
                <DropShadowEffect BlurRadius="14" ShadowDepth="2" Opacity="0.30"/>
            </Border.Effect>
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <DockPanel Margin="2,0,2,10">
                    <TextBlock Text="REGISTRO DE EXECUÇÃO" FontFamily="Segoe UI"
                               FontWeight="Bold" FontSize="14" Foreground="#26364A"
                               VerticalAlignment="Center"/>
                    <Button x:Name="BtnFecharLog" Content="FECHAR" Width="76"
                            Height="30" DockPanel.Dock="Right"
                            Background="#26364A" Foreground="White"/>
                </DockPanel>
                <ListBox x:Name="LstLog" Grid.Row="1" Background="#17212F"
                         Foreground="#DCE6F1" BorderThickness="0"
                         Padding="8" FontSize="11"
                         HorizontalContentAlignment="Stretch"/>
                <TextBlock Grid.Row="2" x:Name="LblCaminhoLog"
                           FontFamily="Segoe UI" FontSize="9" Foreground="#778395"
                           TextWrapping="Wrap" Margin="2,8,2,0"/>
            </Grid>
        </Border>
    </Grid>
</Window>
'@
        $reader = New-Object System.Xml.XmlNodeReader($LogXaml)
        $script:LogWindow = [Windows.Markup.XamlReader]::Load($reader)
        $script:LogWindow.Owner = $Window
        $script:LogList = $script:LogWindow.FindName('LstLog')
        $script:LogList.ItemsSource = $script:LogEntries
        $script:LogWindow.FindName('LblCaminhoLog').Text = "Arquivo: $script:LogFile"
        $script:LogWindow.FindName('BtnFecharLog').Add_Click({ $script:LogWindow.Close() })
        $script:LogWindow.FindName('CartaoLog').Add_MouseLeftButtonDown({
            if ($_.ButtonState -eq [System.Windows.Input.MouseButtonState]::Pressed) {
                try { $script:LogWindow.DragMove() } catch {}
            }
        })
        $script:LogWindow.Add_Closed({ $script:LogWindow = $null; $script:LogList = $null })
        Write-AppLog 'Janela de LOG aberta.' 'OK'
        $null = $script:LogWindow.ShowDialog()
        Write-AppLog 'Janela de LOG fechada.'
    }
}


function Show-ComputerPrompt {
    [xml]$PromptXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Prodabel UCC" Width="390" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
    <Grid Margin="12">
        <Border x:Name="CartaoPrompt" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <StackPanel>
                <TextBlock Text="PRODABEL UCC" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,6"/>
                <TextBlock Text="Informe o IP ou nome da máquina de destino."
                           FontSize="11" Foreground="#647184" Margin="0,0,0,12"/>
                <TextBox x:Name="TxtComputador" Height="34" Padding="8,5"
                         FontSize="13" BorderBrush="#C9D2DE"/>
                <TextBlock Text="Aceitos: IP, fhsfa, fhsfasl ou fhsfaxxx."
                           FontSize="10" Foreground="#778395" Margin="0,6,0,14"/>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                    <Button x:Name="BtnCancelarPrompt" Content="CANCELAR"
                            Width="90" Background="#DDE3EA"/>
                    <Button x:Name="BtnExecutarPrompt" Content="CONTINUAR"
                            Width="100" Background="#087F91" Foreground="White"/>
                </StackPanel>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $reader = New-Object System.Xml.XmlNodeReader($PromptXaml)
    $dialog = [Windows.Markup.XamlReader]::Load($reader)
    $dialog.Owner = $Window
    $input = $dialog.FindName('TxtComputador')
    $result = $null
    $dialog.FindName('BtnCancelarPrompt').Add_Click({ $dialog.DialogResult = $false; $dialog.Close() })
    $dialog.FindName('BtnExecutarPrompt').Add_Click({
        $script:ComputerPromptValue = $input.Text.Trim()
        $dialog.DialogResult = $true
        $dialog.Close()
    })
    $dialog.FindName('CartaoPrompt').Add_MouseLeftButtonDown({ try { $dialog.DragMove() } catch {} })
    $dialog.Add_ContentRendered({ $input.Focus() })
    if ($dialog.ShowDialog()) { $result = $script:ComputerPromptValue }
    $result
}

function Invoke-NativeLogged {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [Parameter(Mandatory)][string[]]$Arguments,
        [Parameter(Mandatory)][string]$Description
    )
    Write-AppLog "$Description — executando: $FilePath $($Arguments -join ' ')"
    $output = & $FilePath @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    foreach ($line in $output) {
        if (-not [string]::IsNullOrWhiteSpace([string]$line)) {
            Write-AppLog "$Description — $line"
        }
    }
    if ($exitCode -ne 0) {
        throw "$Description falhou (código $exitCode)."
    }
}
#Funcao 1 - Prodabel UCC
function Install-ProdabelUCC {
    Invoke-LoggedAction -FunctionName 'Prodabel UCC' -Action {
        $computer = Show-ComputerPrompt
        if ([string]::IsNullOrWhiteSpace($computer)) {
            Write-AppLog 'Instalação Prodabel UCC cancelada pelo usuário.' 'WARN'
            return
        }

        $computer = $computer.Trim().TrimStart('\')
        $isIPv4 = $computer -match '^\d{1,3}(\.\d{1,3}){3}$'
        $isName = $computer -match '^(?i:fhsfa(?:sl|\d{3})?)$'
        if (-not ($isIPv4 -or $isName)) {
            throw "Identificação de máquina inválida: '$computer'. Informe um IPv4, fhsfa, fhsfasl ou fhsfaxxx (três números)."
        }
        if ($isIPv4) {
            foreach ($octet in $computer.Split('.')) {
                if ([int]$octet -gt 255) { throw "Endereço IPv4 inválido: $computer" }
            }
        }

        $source = '\\10.0.0.233\public\Programas dos Setores\- Faturamento -\Prodabel UCC'
        $remoteRoot = "\\$computer\C$"
        $remoteTemp = "\\$computer\C$\Windows\Temp"
        $remoteVbs = Join-Path $remoteTemp 'Prodabel.vbs'
        $remoteShortcut = "\\$computer\C$\Users\Public\Desktop\Prodabel.lnk"
        $localVbs = Join-Path $env:TEMP 'Prodabel.vbs'
        $taskName = 'Criar Atalho Prodabel'

        Write-AppLog "Destino informado: $computer"
        Write-AppLog "Verificando origem: $source"
        if (-not (Test-Path -LiteralPath $source)) {
            throw "Pasta de origem inacessível: $source"
        }
        if (-not (Test-Path -LiteralPath $remoteRoot)) {
            throw "Não foi possível acessar \\$computer\C$. Verifique conectividade, compartilhamento administrativo e permissões."
        }

        Write-AppLog "Iniciando cópia dos arquivos da origem para C:\ de $computer."
        $items = @(Get-ChildItem -LiteralPath $source -Force)
        if ($items.Count -eq 0) { throw "A pasta de origem está vazia: $source" }
        foreach ($item in $items) {
            Copy-Item -LiteralPath $item.FullName -Destination $remoteRoot -Recurse -Force -ErrorAction Stop
            Write-AppLog "Copiado para $computer`: $($item.Name)" 'OK'
        }
        Write-AppLog "Cópia dos arquivos concluída em $computer." 'OK'

        $vbsContent = @'
Set WshShell = CreateObject("WScript.Shell")
Set Shortcut = WshShell.CreateShortcut("C:\Users\Public\Desktop\Prodabel.lnk")
Shortcut.TargetPath = "C:\sa04z_bd\sa04z.exe"
Shortcut.WorkingDirectory = "C:\sa04z_bd"
Shortcut.IconLocation = "C:\sa04z_bd\sa04z.exe,0"
Shortcut.Save
'@
        Set-Content -LiteralPath $localVbs -Value $vbsContent -Encoding ASCII -Force
        if (-not (Test-Path -LiteralPath $localVbs)) {
            throw 'Falha ao criar o arquivo VBS local.'
        }
        Write-AppLog "Arquivo VBS criado: $localVbs" 'OK'

        try {
            Copy-Item -LiteralPath $localVbs -Destination $remoteVbs -Force -ErrorAction Stop
            Write-AppLog "Script VBS enviado para $computer`: $remoteVbs" 'OK'

            $startAt = (Get-Date).AddMinutes(2).ToString('HH:mm')
            $scheduleDate = (Get-Date).ToString('MM/dd/yyyy')
            Invoke-NativeLogged -FilePath "$env:SystemRoot\System32\schtasks.exe" -Description 'Criar tarefa remota' -Arguments @(
                '/Create','/S',$computer,'/RU','SYSTEM','/SC','ONCE','/SD',$scheduleDate,
                '/ST',$startAt,'/TN',$taskName,'/TR','wscript.exe C:\Windows\Temp\Prodabel.vbs','/F'
            )
            Invoke-NativeLogged -FilePath "$env:SystemRoot\System32\schtasks.exe" -Description 'Executar tarefa remota' -Arguments @(
                '/Run','/S',$computer,'/TN',$taskName
            )

            $shortcutCreated = $false
            for ($attempt = 1; $attempt -le 20; $attempt++) {
                Start-Sleep -Seconds 1
                if (Test-Path -LiteralPath $remoteShortcut) {
                    $shortcutCreated = $true
                    break
                }
            }
            if (-not $shortcutCreated) {
                throw "A tarefa foi executada, mas o atalho não foi localizado em $remoteShortcut. Verifique se C:\sa04z_bd\sa04z.exe existe na máquina."
            }
            Write-AppLog "Atalho Prodabel criado com sucesso em $computer`: C:\Users\Public\Desktop\Prodabel.lnk" 'OK'
        }
        finally {
            try {
                & "$env:SystemRoot\System32\schtasks.exe" /Delete /S $computer /TN $taskName /F 2>&1 | ForEach-Object {
                    if (-not [string]::IsNullOrWhiteSpace([string]$_)) { Write-AppLog "Limpeza da tarefa: $_" }
                }
                Write-AppLog "Solicitada remoção da tarefa remota '$taskName'."
            } catch {
                Write-AppLog "Não foi possível remover a tarefa remota: $($_.Exception.Message)" 'WARN'
            }
            if (Test-Path -LiteralPath $remoteVbs) {
                Remove-Item -LiteralPath $remoteVbs -Force -ErrorAction SilentlyContinue
                Write-AppLog "Arquivo VBS remoto removido de $computer."
            }
            if (Test-Path -LiteralPath $localVbs) {
                Remove-Item -LiteralPath $localVbs -Force -ErrorAction SilentlyContinue
                Write-AppLog 'Arquivo VBS temporário local removido.'
            }
        }
    }
}

# Botões superiores
$script:BtnSobre.Add_Click({ Show-AboutWindow })
$script:BtnAjuda.Add_Click({ Show-HelpWindow })

# Configurações: botão mantido intencionalmente sem ação.
$script:BtnConfig.Add_Click({
    # ========================================================
    # INSIRA AQUI FUTURAMENTE AS FUNÇÕES DO BOTÃO CONFIGURAÇÕES
    # ========================================================
})

# Botão LOG no rodapé
$script:BtnLog.Add_Click({ Show-LogWindow })

# Primeira ferramenta: instalação/cópia Prodabel UCC.
$script:BtnFerramenta1.Add_Click({ Install-ProdabelUCC })

# As ferramentas 02 a 05 permanecem reservadas para implementação futura.

$Window.Add_Closed({
    Write-AppLog 'Encerramento da janela principal.' 'OK'
})

Write-AppLog 'Interface carregada com sucesso.' 'OK'
$null = $Window.ShowDialog()
Write-AppLog 'Aplicativo encerrado.'
