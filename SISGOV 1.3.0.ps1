$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
# ============================================================
# Faturamento Assist 1.1
# ============================================================
$script:LogDirectory = Join-Path $env:LOCALAPPDATA 'Faturamento Assist\Logs'
$script:LogFile = Join-Path $script:LogDirectory ("Faturamento Assist_{0}.log" -f (Get-Date -Format 'yyyyMMdd'))
$script:LogEntries = New-Object 'System.Collections.ObjectModel.ObservableCollection[string]'
$script:LogWindow = $null
$script:LogList = $null
# ====================================================
# FUNCAO LOG 
# ====================================================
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
				$script:LogList.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
			}
		}
    }
    catch {
        # Evita que uma falha no próprio sistema de log interrompa a interface.
    }
}
# ====================================================
# FUNCAO LOG 
# ====================================================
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
            $_.Exception.Message, 'Erro - Faturamento Assist',
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Error
        ) | Out-Null
    }
}
Write-AppLog 'Inicialização do Faturamento Assist'
# ====================================================
# INTERFACE PRINCIPAL
# ====================================================
[xml]$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Faturamento Assist"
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
                            <!-- Botão pressionado -->
							<Trigger Property="IsPressed" Value="True">
								<Setter TargetName="Borda" Property="Background" Value="#087F91"/>
								<Setter TargetName="Borda" Property="Opacity" Value="1"/>
							</Trigger>

							<!-- Botão desabilitado -->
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
                    <TextBlock Text="Faturamento Assist 🔧" FontSize="24" FontWeight="Bold" Foreground="#26364A"/>
                    <TextBlock Text="Instalador de Softwares do Faturamento" FontSize="11" Foreground="#778395"/>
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
                <Button x:Name="BtnFerramenta1" Content="PRODABEL - UCC" Height="48"/>
                <Button x:Name="BtnFerramenta2" Content="PRODABEL - USL" Height="48"/>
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
            <TextBlock Text="Faturamento Assist" VerticalAlignment="Center"
                       Foreground="#8792A1" FontSize="10" Margin="3,0"/>
            <Button x:Name="BtnLog" Grid.Column="1" Content="LOG" Width="58" Height="27"
                    FontSize="10" Margin="0" Padding="6,2"
                    Background="#26364A" Foreground="White" ToolTip="Visualizar registro de execução"/>
        </Grid>
    </Grid>
</Window>
'@
# ====================================================
# MAPEAMENTO DE BOTOES E VARIAVEIS
# ====================================================
$Reader = New-Object System.Xml.XmlNodeReader($Xaml)
$Window = [Windows.Markup.XamlReader]::Load($Reader)
$script:Window = $Window
$script:BtnSobre = $Window.FindName('BtnSobre')
$script:BtnAjuda = $Window.FindName('BtnAjuda')
$script:BtnConfig = $Window.FindName('BtnConfig')
$script:BtnLog = $Window.FindName('BtnLog')
$script:BtnFerramenta1 = $Window.FindName('BtnFerramenta1')
$script:BtnFerramenta2 = $Window.FindName('BtnFerramenta2')
$script:HelpWindow = $null
# ====================================================
# ====================================================
# ===========        FUNCOES             =============
# ====================================================

# ====================================================
# FUNCAO JANELA SOBRE - WPF SEPARADO PARA NOVA ABA
# ====================================================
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
                <TextBlock Text="🔧 Faturamento Assist" FontSize="24" FontWeight="Bold"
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
# ====== DECLARACAO DE BOTOES E VARIAVES   =============================================
        $reader = New-Object System.Xml.XmlNodeReader($AboutXaml)
        $about = [Windows.Markup.XamlReader]::Load($reader)
        $about.Owner = $Window
        $about.FindName('BtnFechar').Add_Click({ $about.Close() })
        $about.FindName('Cartao').Add_MouseLeftButtonDown({ $about.DragMove() })
        $about.Add_KeyDown({
            param($sender, $e)
            if ($e.Key -eq [System.Windows.Input.Key]::Escape) { $sender.Close() }
        })
		# ====================================================
        # Efeito de cores animadas na versão, mantido do botão Sobre original.
		# ====================================================
		# CORES - VERMELHO AZUL E VERDE
		$random = New-Object System.Random
		$brush = New-Object System.Windows.Media.SolidColorBrush(
			[System.Windows.Media.Color]::FromRgb(255,0,0))
		$versionText = $about.FindName('TxtVersao')
		$versionText.Foreground = $brush
		# Apenas vermelho, verde e azul
		$cores = @(
			[System.Windows.Media.Color]::FromRgb(255,0,0),
			[System.Windows.Media.Color]::FromRgb(0,200,0),
			[System.Windows.Media.Color]::FromRgb(0,90,255)
		)
		$timer = New-Object System.Windows.Threading.DispatcherTimer
		$timer.Interval = [TimeSpan]::FromMilliseconds(900)
		$timer.Add_Tick({
			$color = $cores[$random.Next(0, $cores.Count)]
			$animation = New-Object System.Windows.Media.Animation.ColorAnimation
			$animation.To = $color
			$animation.Duration = [TimeSpan]::FromMilliseconds(600)
			$brush.BeginAnimation([System.Windows.Media.SolidColorBrush]::ColorProperty, $animation)
		})
#		 DESABILITADO VARIAS CORES ALEATORIAS
#        $random = New-Object System.Random
#        $brush = New-Object System.Windows.Media.SolidColorBrush(
#            [System.Windows.Media.Color]::FromRgb(8,127,145))
#        $versionText = $about.FindName('TxtVersao')
#        $versionText.Foreground = $brush
#        $timer = New-Object System.Windows.Threading.DispatcherTimer
#        $timer.Interval = [TimeSpan]::FromMilliseconds(900)
#        $timer.Add_Tick({
#            $h = $random.Next(0,360); $sat = 0.85; $val = 0.75
#            $c = $val * $sat
#            $x = $c * (1 - [math]::Abs((($h / 60) % 2) - 1))
#            $m = $val - $c
#            switch ([int][math]::Floor($h / 60)) {
#                0 { $r=$c; $g=$x; $b=0 }
#                1 { $r=$x; $g=$c; $b=0 }
#                2 { $r=0; $g=$c; $b=$x }
#                3 { $r=0; $g=$x; $b=$c }
#                4 { $r=$x; $g=0; $b=$c }
#                default { $r=$c; $g=0; $b=$x }
#            }
#            $color = [System.Windows.Media.Color]::FromRgb(
#                [byte](($r+$m)*255), [byte](($g+$m)*255), [byte](($b+$m)*255))
#            $animation = New-Object System.Windows.Media.Animation.ColorAnimation
#            $animation.To = $color
#            $animation.Duration = [TimeSpan]::FromMilliseconds(600)
#            $brush.BeginAnimation([System.Windows.Media.SolidColorBrush]::ColorProperty, $animation)
#        })
        $timer.Start()
        $about.Add_Closed({ $timer.Stop() })
        Write-AppLog 'Janela Sobre aberta.' 'OK'
        $null = $about.ShowDialog()
        Write-AppLog 'Janela Sobre fechada.'
    }
}

# ====================================================
# FUNCAO JANELA AJUDA - WPF SEPARADO PARA ABA
# ====================================================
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
#		===  Declaracao de variaveis e botoes ===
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
# ====================================================
# FUNCAO JANELA LOG - WPF SEPARADO PARA NOVA ABA
# ====================================================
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
                            Background="#26364A" Foreground="White" Margin="420,0,0,0"/>
                </DockPanel>
                <ListBox x:Name="LstLog" Grid.Row="1" Background="#DAEDF2"
                         Foreground="#4F5357" BorderThickness="0"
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
				if (Test-Path -LiteralPath $script:LogFile) {
			$script:LogEntries.Clear()
			Get-Content -LiteralPath $script:LogFile -Encoding UTF8 | ForEach-Object {
				$script:LogEntries.Add($_)
			}
			if ($script:LogList.Items.Count -gt 0) {
				$script:LogList.ScrollIntoView($script:LogList.Items[$script:LogList.Items.Count - 1])
			}
		}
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
# ========================================================
# POPUP solicitando dados da maquina
# ========================================================
function Show-ComputerPrompt {
	param([string]$Nome = 'UCC')
    [xml]$PromptXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Prodabel - UCC" Width="390" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
		<!-- BOtao arredondado -->
		<Window.Resources>
			<Style TargetType="{x:Type Button}">
				<Setter Property="Height" Value="34"/>
				<Setter Property="Padding" Value="10,5"/>
				<Setter Property="FontWeight" Value="SemiBold"/>
				<Setter Property="Cursor" Value="Hand"/>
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
									<Setter TargetName="Borda" Property="Opacity" Value="0.7"/>
								</Trigger>
							</ControlTemplate.Triggers>
						</ControlTemplate>
					</Setter.Value>
				</Setter>
			</Style>
		</Window.Resources>
    <Grid Margin="12">
        <Border x:Name="CartaoPrompt" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <StackPanel>
                <TextBlock Text="Instalação PRODABEL" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,6"/>
                <TextBlock Text="Informe o IP ou nome da máquina de destino."
                           FontSize="11" Foreground="#647184" Margin="0,0,0,12"/>
                <TextBox x:Name="TxtComputador" Height="34" Padding="8,5"
                         FontSize="13" BorderBrush="#C9D2DE"/>
                <TextBlock Text=" "
                           FontSize="10" Foreground="#778395" Margin="0,6,0,14"/>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                    <Button x:Name="BtnCancelarPrompt" Content="CANCELAR"
                            Width="90" Background="#DDE3EA"  Margin="0,0,10,0"/>
                    <Button x:Name="BtnExecutarPrompt" Content="CONTINUAR"
                            Width="100" Background="#087F91" Foreground="White"/>
                </StackPanel>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $dialog = $null
    try {
        $reader = New-Object System.Xml.XmlNodeReader($PromptXaml)
        $dialog = [Windows.Markup.XamlReader]::Load($reader)
        if ($null -eq $dialog) { throw 'O XAML não retornou uma janela válida.' }

        # Define o proprietário somente se a janela principal ainda estiver disponível.
        if ($null -ne $Window -and $Window.IsLoaded) {
            $dialog.Owner = $Window
            $dialog.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
        }
        else {
            $dialog.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
        }

        $textBox = $dialog.FindName('TxtComputador')
        $cancelButton = $dialog.FindName('BtnCancelarPrompt')
        $runButton = $dialog.FindName('BtnExecutarPrompt')
        $card = $dialog.FindName('CartaoPrompt')
        if ($null -eq $textBox -or $null -eq $cancelButton -or $null -eq $runButton -or $null -eq $card) {
            throw 'Não foi possível localizar os controles da janela Prodabel UCC.'
        }

        $cancelButton.Add_Click({
            # Definir DialogResult já fecha a janela; não chamar Close() novamente.
            $dialog.DialogResult = $false
        }.GetNewClosure())
        $runButton.Add_Click({
            # O texto permanece no próprio controle; não usar variável local capturada
            # por GetNewClosure,ela pode não atualizar a variável do escopo pai.
            if ([string]::IsNullOrWhiteSpace($textBox.Text)) {
                [System.Windows.MessageBox]::Show(
                    'Informe o IP ou nome da máquina.', 'Prodabel UCC',
                    [System.Windows.MessageBoxButton]::OK,
                    [System.Windows.MessageBoxImage]::Warning
                ) | Out-Null
                return
            }
            # Definir DialogResult já fecha a janela modal; não chamar Close() novamente.
            $dialog.DialogResult = $true
        }.GetNewClosure())
        $card.Add_MouseLeftButtonDown({
            try { $dialog.DragMove() } catch { }
        }.GetNewClosure())
        $dialog.Add_ContentRendered({
            $textBox.Focus() | Out-Null
        }.GetNewClosure())

        Write-AppLog 'Exibindo janela de destino Prodabel UCC.'
        $dialogResult = $dialog.ShowDialog()
        Write-AppLog "Janela de destino encerrada. Resultado: $dialogResult"
        if ($dialogResult -eq $true) {
            $computerName = $textBox.Text.Trim()
            Write-AppLog "Destino recebido na janela: $computerName" 'OK'
            return $computerName
        }
        return $null
    }
    catch {
        $detail = $_.Exception.ToString()
        Write-AppLog "Falha ao abrir/usar a janela de destino Prodabel UCC: $detail" 'ERROR'
        throw
    }
    finally {
        if ($null -ne $dialog) {
            try { $dialog.Close() } catch { }
        }
        $dialog = $null
    }
}
# ========================================================
# Desabilitado por enquanto
# ========================================================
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
# ========================================================
# Janela de Progresso
# ========================================================
function Show-ProgressWindow {
    param(
        [string]$ComputerName,
        [string]$Nome = 'UCC'
    )
    [xml]$ProgressXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Faturamento Assist - Em execução" Width="440" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI" Topmost="True">
    <Grid Margin="12">
        <Border Background="#F1F4F8" CornerRadius="13" BorderBrush="#D5DCE5"
                BorderThickness="1" Padding="22">
            <StackPanel>
                <TextBlock Text="PRODABEL UCC" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,5"/>
                <TextBlock x:Name="TxtProgressComputer" FontSize="11" Foreground="#647184"
                           Margin="0,0,0,15"/>
                <TextBlock x:Name="TxtProgressStatus" Text="Preparando..." FontSize="12"
                           Foreground="#26364A" TextWrapping="Wrap" Margin="0,0,0,10"/>
                <ProgressBar x:Name="BarProgress" Height="13" Minimum="0" Maximum="100"
                             IsIndeterminate="False" Value="0"/>
                <TextBlock x:Name="TxtProgressPercent" Text="0%" FontSize="10"
                           Foreground="#647184" HorizontalAlignment="Right" Margin="0,6,0,0"/>
                <TextBlock Text="Aguarde. Não feche o aplicativo durante a operação."
                           FontSize="10" Foreground="#778395" Margin="0,13,0,0"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $reader = New-Object System.Xml.XmlNodeReader($ProgressXaml)
    $window = [Windows.Markup.XamlReader]::Load($reader)
    if ($null -ne $script:Window -and $script:Window.IsLoaded) { $window.Owner = $script:Window }
    $window.FindName('TxtProgressComputer').Text = "Computador de destino: $ComputerName"
    $script:ProgressWindow = $window
    $script:ProgressStatus = $window.FindName('TxtProgressStatus')
    $script:ProgressBar = $window.FindName('BarProgress')
    $script:ProgressPercent = $window.FindName('TxtProgressPercent')
    $window.Show()
    $window.UpdateLayout()
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Write-AppLog "Popup de progresso aberto para $ComputerName."
}
# ========================================================
# Atualizacao de barra de progresso
# ========================================================
function Update-ProgressWindow {
    param(
        [Parameter(Mandatory)][string]$Status,
        [ValidateRange(0,100)][int]$Percent
    )
    if ($null -eq $script:ProgressWindow) { return }
    $script:ProgressStatus.Text = $Status
    $script:ProgressBar.Value = $Percent
    $script:ProgressPercent.Text = "$Percent%"
    $script:ProgressWindow.UpdateLayout()
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Write-AppLog ("Progresso {0}% — {1}" -f $Percent, $Status)
}
# ========================================================
# Fechar barra de progresso ao encerrar
# ========================================================
function Close-ProgressWindow {
    if ($null -ne $script:ProgressWindow) {
        try { $script:ProgressWindow.Close() } catch { }
    }
    $script:ProgressWindow = $null
    $script:ProgressStatus = $null
    $script:ProgressBar = $null
    $script:ProgressPercent = $null
}
# ========================================================
# Instalação Prodabel UCC
# ========================================================
function Install-Prodabel {
    param([Parameter(Mandatory)][ValidateSet('UCC','USL')][string]$Nome)
    $computer = Show-ComputerPrompt -Nome $Nome
    if ([string]::IsNullOrWhiteSpace($computer)) {
        Write-AppLog 'Instalação Prodabel UCC cancelada pelo usuário.' 'WARN'
        return
    }

    $computer = $computer.Trim().TrimStart('\\')
    $isIPv4 = $computer -match '^\d{1,3}(\.\d{1,3}){3}$'
    $isName = $computer -match '^(?i:fhsfa(?:sl|\d{3})?)$'
    if (-not ($isIPv4 -or $isName)) {
        [System.Windows.MessageBox]::Show("Identificação de máquina inválida: '$computer'. Informe um IPv4, fhsfa, fhsfasl ou fhsfaxxx (três números).", 'Prodabel UCC', 'OK', 'Warning') | Out-Null
        Write-AppLog "Identificação de máquina inválida: $computer" 'ERROR'
        return
    }
    if ($isIPv4) {
        foreach ($octet in $computer.Split('.')) {
            if ([int]$octet -gt 255) {
                [System.Windows.MessageBox]::Show("Endereço IPv4 inválido: $computer", 'Prodabel UCC', 'OK', 'Warning') | Out-Null
                Write-AppLog "Endereço IPv4 inválido: $computer" 'ERROR'
                return
            }
        }
    }
    Show-ProgressWindow -ComputerName $computer -Nome $Nome
    try {
        Invoke-LoggedAction -FunctionName "Prodabel $Nome" -Action {
            $source = "\\10.0.0.233\public\Programas dos Setores\- Faturamento -\Prodabel $Nome"
            $remoteRoot = "\\$computer\C$"
            $remotePublicDesktop = "\\$computer\C$\Users\Public\Desktop"
            $pastaLocal = if ($Nome -eq 'USL') { 'C:\sa04_bd_usl' } else { 'C:\sa04z_bd' }
			$pastaRemota = if ($Nome -eq 'USL') { 'sa04_bd_usl' } else { 'sa04z_bd' }
			$remoteExecutable = "\\$computer\C$\$pastaRemota\sa04z.exe"
            $remoteShortcut = Join-Path $remotePublicDesktop "Prodabel $Nome.lnk"

            Update-ProgressWindow 'Validando acesso à pasta de origem...' 5
            Write-AppLog "Destino informado: $computer"
            if (-not (Test-Path -LiteralPath $source)) { throw "Pasta de origem inacessível: $source" }
            Update-ProgressWindow 'Verificando acesso administrativo à máquina...' 12
            if (-not (Test-Path -LiteralPath $remoteRoot)) { throw "Não foi possível acessar \\$computer\C$. Verifique conectividade, compartilhamento administrativo e permissões." }

            Update-ProgressWindow 'Preparando os arquivos para cópia...' 18
            $items = @(Get-ChildItem -LiteralPath $source -Force)
            if ($items.Count -eq 0) { throw "A pasta de origem está vazia: $source" }
            $index = 0
            foreach ($item in $items) {
                $index++
                $percent = [Math]::Min(75, [int](18 + (57 * $index / $items.Count)))
                Update-ProgressWindow ("Copiando: {0} ({1} de {2})" -f $item.Name, $index, $items.Count) $percent
                Copy-Item -LiteralPath $item.FullName -Destination $remoteRoot -Recurse -Force -ErrorAction Stop
                Write-AppLog "Copiado para $computer`: $($item.Name)" 'OK'
            }
            Update-ProgressWindow 'Cópia concluída. Verificando executável...' 80
            if (-not (Test-Path -LiteralPath $remoteExecutable)) { throw "O executável não foi encontrado: $pastaLocal\sa04z.exe em $computer." }

            Update-ProgressWindow 'Preparando a Área de Trabalho Pública...' 86
            if (-not (Test-Path -LiteralPath $remotePublicDesktop)) {
                New-Item -Path $remotePublicDesktop -ItemType Directory -Force -ErrorAction Stop | Out-Null
                Write-AppLog "Pasta Desktop Público criada em $computer`: C:\Users\Public\Desktop" 'OK'
            }

            Update-ProgressWindow 'Criando o atalho Prodabel...' 92
            $wshShell = $null
            $shortcut = $null
            try {
                $wshShell = New-Object -ComObject WScript.Shell -ErrorAction Stop
                $shortcut = $wshShell.CreateShortcut($remoteShortcut)
                $shortcut.TargetPath = "$pastaLocal\sa04z.exe"
				$shortcut.WorkingDirectory = $pastaLocal
				$shortcut.IconLocation = "$pastaLocal\sa04z.exe,0"
                $shortcut.Save()
                if (-not (Test-Path -LiteralPath $remoteShortcut)) { throw "Não foi possível confirmar a criação do atalho: $remoteShortcut" }
                Write-AppLog "Atalho Prodabel $Nome criado com sucesso em $computer`: C:\Users\Public\Desktop\Prodabel $Nome.lnk" 'OK'
            }
            finally {
                if ($null -ne $shortcut) { try { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) } catch { } }
                if ($null -ne $wshShell) { try { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($wshShell) } catch { } }
                $shortcut = $null; $wshShell = $null
            }
            Update-ProgressWindow 'Instalação Prodabel UCC concluída com sucesso!' 100
            Write-AppLog "Processo Prodabel UCC concluído para $computer." 'OK'
        }
    }
    finally {
        if ($null -ne $script:ProgressWindow) {
            if ($script:ProgressBar.Value -ge 100) {
                Start-Sleep -Milliseconds 900
            }
            Close-ProgressWindow
        }
    }
}
# ========================================================
# BOTOES CLICK
# ========================================================
# AJUDA E SOBRE
$script:BtnSobre.Add_Click({ Show-AboutWindow })
$script:BtnAjuda.Add_Click({ Show-HelpWindow })
# Botão LOG no rodapé
$script:BtnLog.Add_Click({ Show-LogWindow })
# Configurações: botão mantido intencionalmente sem ação.
$script:BtnConfig.Add_Click({
})
# ========================================================
# BOTOES DOS PROGRAMAS A SEREM INSTALADOS
# ========================================================
# Primeira ferramenta: instalação/cópia Prodabel UCC.
$script:BtnFerramenta1.Add_Click({ Install-Prodabel -Nome 'UCC' })
# Segunda ferramenta: instalação/cópia Prodabel USL.
$script:BtnFerramenta2.Add_Click({ Install-Prodabel -Nome 'USL' })

# ========================================================
# FINAL CODIGO.
$Window.Add_Closed({
    Write-AppLog 'Encerramento da janela principal.' 'OK'
})
Write-AppLog 'Interface carregada com sucesso.' 'OK'
$null = $Window.ShowDialog()
Write-AppLog 'Aplicativo encerrado.'
