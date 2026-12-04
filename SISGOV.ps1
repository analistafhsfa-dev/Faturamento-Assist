$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
# ============================================================
# Faturamento Assist 1.6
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
                        Margin="0,20,0,0" ToolTip="Como usar"/>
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
                <Button x:Name="BtnFerramenta3" Content="APAC" Height="48"/>
                <Button x:Name="BtnFerramenta4" Content="BPA" Height="48"/>
                <Button x:Name="BtnFerramenta5" Content="SISAIH" Height="48"/>
            </StackPanel>
        </Border>

        <!-- Rodapé -->
        <Grid Grid.Row="2">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBlock x:Name="TxtServLocal" Text="Acesso a pasta base Faturamento" VerticalAlignment="Center"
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
$script:BtnLog = $Window.FindName('BtnLog')
$script:BtnFerramenta1 = $Window.FindName('BtnFerramenta1')
$script:BtnFerramenta2 = $Window.FindName('BtnFerramenta2')
$script:BtnFerramenta3 = $Window.FindName('BtnFerramenta3')
$script:BtnFerramenta4 = $Window.FindName('BtnFerramenta4')
$script:BtnFerramenta5 = $Window.FindName('BtnFerramenta5')
$script:HelpWindow = $null
$script:TxtServLocal = $Window.FindName('TxtServLocal')
$script:TxtServLocal.Add_MouseLeftButtonDown({
    Invoke-LoggedAction -FunctionName 'ServLocaL' -Action {
        $pastaServ = '\\10.0.12.68\c$\temp\Faturamento'
        Write-AppLog "Abrindo pasta: $pastaServ"
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $pastaServ)
    }
})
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
                        <TextBlock x:Name="TxtVersao" Text="Versão 1.6" FontSize="13"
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
                <TextBlock Text="Prodabel UCC e USL - Ao abrir o POPUP inserir o IP ou ID da maquina e continuar, sera enviado para a maquina os arquivos e criado um atalho na area de trabalho.&#10;&#10;APAC\BPA\SISAIH - Verifica a versão atual ao clicar em um deles, se existir versão atual comparada a ultima baixada, é feito o download automático e após aberto a lista de maquina do setor Faturamento, pode selecionar as desejadas, marcar todas, desmarcar todas ou inserir manualmente a maquina que sera enviado para 'C:\temp' desta(as) maquina(as) após clicar em ENVIO.&#10;&#10;Clicar em 'Acesso a pasta base Faturamento' no rodapé abre a pasta base APAC\BPA\Sisaih para onde vão as versoes baixadas antes de serem direcionadas as maquinas."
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
	param([string]$Nome = 'UCC', [string]$Titulo = 'Instalação PRODABEL', $OwnerWindow = $null)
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
                <TextBlock x:Name="TxtPromptTitulo" Text="Instalação PRODABEL" FontSize="17" FontWeight="Bold"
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
        if ($null -ne $OwnerWindow) {
            $dialog.Owner = $OwnerWindow
            $dialog.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
        }
        elseif ($null -ne $Window -and $Window.IsLoaded) {
            $dialog.Owner = $Window
            $dialog.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
        }
        else {
            $dialog.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
        }

        $dialog.FindName('TxtPromptTitulo').Text = $Titulo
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
                    'Informe o IP ou nome da máquina.', $Titulo,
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
        [string]$Nome = 'UCC',
        [string]$Title = 'PRODABEL UCC',
        [string]$Subtitle = '',
        $OwnerWindow = $null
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
                <TextBlock x:Name="TxtProgressTitle" Text="PRODABEL UCC" FontSize="17" FontWeight="Bold"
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
    if ($null -ne $OwnerWindow) { $window.Owner = $OwnerWindow }
    elseif ($null -ne $script:Window -and $script:Window.IsLoaded) { $window.Owner = $script:Window }
    $window.FindName('TxtProgressTitle').Text = $Title
    if ([string]::IsNullOrWhiteSpace($Subtitle)) {
        $window.FindName('TxtProgressComputer').Text = "Computador de destino: $ComputerName"
    }
    else {
        $window.FindName('TxtProgressComputer').Text = $Subtitle
    }
    $script:ProgressWindow = $window
    $script:ProgressStatus = $window.FindName('TxtProgressStatus')
    $script:ProgressBar = $window.FindName('BarProgress')
    $script:ProgressPercent = $window.FindName('TxtProgressPercent')
    $window.Show()
    $window.UpdateLayout()
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    Write-AppLog ("Popup de progresso aberto: {0} {1}" -f $Title, $ComputerName)
}
# ========================================================
# Atualizacao de barra de progresso
# ========================================================
function Update-ProgressWindow {
    param(
        [Parameter(Mandatory)][string]$Status,
        [ValidateRange(0,100)][int]$Percent,
        [switch]$NoLog
    )
    if ($null -eq $script:ProgressWindow) { return }
    $script:ProgressStatus.Text = $Status
    $script:ProgressBar.Value = $Percent
    $script:ProgressPercent.Text = "$Percent%"
    $script:ProgressWindow.UpdateLayout()
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    if (-not $NoLog) { Write-AppLog ("Progresso {0}% — {1}" -f $Percent, $Status) }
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
# APAC - CONFIGURACOES
# ========================================================
$script:ApacFtpUrl = 'ftp://arpoador.datasus.gov.br/siasus/APAC/'
$script:ApacFolder = '\\10.0.12.68\c$\temp\Faturamento\apac'
$script:ApacMachines = @(
    'fhsfa664','fhsfa631','fhsfa297','fhsfa478','fhsfa565','fhsfa548',
    'fhsfa009','fhsfa564','fhsfa412','fhsfa253','fhsfa310','fhsfa195',
    'fhsfa014','fhsfa012','fhsfa413','fhsfa089','fhsfa161','fhsfa191',
    'fhsfa524','fhsfa740','fhsfa739','fhsfa738','fhsfa623'
)
$script:ApacExePath = $null
$script:ApacTxtPath = $null
$script:ApacLayoutPath = $null
$script:ApacDialog = $null
$script:ApacChecks = @()
# ========================================================
# APAC - VALIDACAO DE MAQUINA (IPv4, fhsfa, fhsfasl, fhsfaXXX)
# ========================================================
function ConvertTo-MachineId {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return $null }
    $v = $Value.Trim().TrimStart('\')
    $isIPv4 = $v -match '^\d{1,3}(\.\d{1,3}){3}$'
    $isName = $v -match '^(?i:fhsfa(?:sl|\d{3})?)$'
    if (-not ($isIPv4 -or $isName)) { return $null }
    if ($isIPv4) {
        foreach ($octet in $v.Split('.')) {
            if ([int]$octet -gt 255) { return $null }
        }
    }
    return $v
}
# ========================================================
# APAC - NUMERO DA VERSAO A PARTIR DO NOME (APACMAG_0403.exe -> 403)
# ========================================================
function Get-ApacVersionNumber {
    param([string]$Name)
    if ($Name -match '(?i)^APACMAG\D*(\d+)') { return [long]$Matches[1] }
    return [long]0
}
# ========================================================
# APAC - FTP (listagem e download, anonimo)
# ========================================================
function New-ApacFtpRequest {
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$Method)
    $req = [System.Net.FtpWebRequest]::Create($Url)
    $req.Method = $Method
    $req.UseBinary = $true
    $req.UsePassive = $true
    $req.KeepAlive = $false
    $req.Proxy = $null
    $req.Timeout = 30000
    $req.ReadWriteTimeout = 30000
    $req.Credentials = New-Object System.Net.NetworkCredential('anonymous', 'anonymous@faturamento')
    return $req
}
function Get-ApacFtpList {
    $req = New-ApacFtpRequest -Url $script:ApacFtpUrl -Method ([System.Net.WebRequestMethods+Ftp]::ListDirectory)
    $resp = $req.GetResponse()
    try {
        $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
        try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
    }
    finally { $resp.Close() }
    $names = @()
    foreach ($line in ($text -split "\r?\n")) {
        $n = ($line.Trim() -replace '^.*/', '')
        if (-not [string]::IsNullOrWhiteSpace($n)) { $names += $n }
    }
    return $names
}
function Save-ApacFtpFile {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Destination,
        [int]$PercentStart = 0,
        [int]$PercentEnd = 100
    )
    $url = $script:ApacFtpUrl.TrimEnd('/') + '/' + [System.Uri]::EscapeDataString($Name)
    $size = -1
    try {
        $sizeReq = New-ApacFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::GetFileSize)
        $sizeResp = $sizeReq.GetResponse()
        $size = [long]$sizeResp.ContentLength
        $sizeResp.Close()
    }
    catch { $size = -1 }
    $req = New-ApacFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::DownloadFile)
    $resp = $req.GetResponse()
    $inStream = $resp.GetResponseStream()
    $outStream = [System.IO.File]::Create($Destination)
    try {
        $buffer = New-Object byte[] 65536
        $total = [long]0
        $lastPercent = -1
        while (($read = $inStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $outStream.Write($buffer, 0, $read)
            $total += $read
            if ($size -gt 0) {
                $p = [int]($PercentStart + (($PercentEnd - $PercentStart) * [Math]::Min(1.0, $total / $size)))
                if ($p -ne $lastPercent) {
                    $lastPercent = $p
                    Update-ProgressWindow ("Baixando {0} ({1:N0} KB)..." -f $Name, ($total / 1KB)) $p -NoLog
                }
            }
        }
    }
    finally {
        $outStream.Close()
        $inStream.Close()
        $resp.Close()
    }
    Write-AppLog ("Download concluído: {0} ({1:N0} bytes)" -f $Name, $total) 'OK'
}
# ========================================================
# APAC - VERIFICA VERSAO (pasta de rede x FTP) E BAIXA SE MAIS RECENTE
# ========================================================
function Get-ApacUpdateInfo {
    $pasta = $script:ApacFolder
    Update-ProgressWindow 'Acessando a pasta de versões APAC...' 5
    if (-not (Test-Path -LiteralPath $pasta)) {
        Write-AppLog "Pasta $pasta não existe. Tentando criar." 'WARN'
        try { New-Item -Path $pasta -ItemType Directory -Force -ErrorAction Stop | Out-Null }
        catch { throw "Não foi possível acessar/criar a pasta: $pasta ($($_.Exception.Message))" }
    }

    Update-ProgressWindow 'Lendo a versão atual da pasta...' 15
    $localExe = Get-ChildItem -LiteralPath $pasta -Filter 'APACMAG*.exe' -File -ErrorAction SilentlyContinue |
        Sort-Object { Get-ApacVersionNumber $_.Name } -Descending | Select-Object -First 1
    $localVer = if ($localExe) { Get-ApacVersionNumber $localExe.Name } else { [long]-1 }
    $localName = if ($localExe) { $localExe.Name } else { 'nenhuma' }
    Write-AppLog "Versão na pasta: $localName"

    Update-ProgressWindow 'Consultando o FTP do DATASUS...' 30
    $names = @(Get-ApacFtpList)
    Write-AppLog ("FTP listado: {0} itens." -f $names.Count)
    $ftpExe = $names | Where-Object { $_ -match '(?i)^APACMAG.*\.exe$' } |
        Sort-Object { Get-ApacVersionNumber $_ } -Descending | Select-Object -First 1
    if (-not $ftpExe) { throw 'Nenhum arquivo APACMAG*.exe encontrado no FTP.' }
    $ftpTxt = $names | Where-Object { $_ -match '(?i)^LERNOTAS.*\.txt$' } | Select-Object -First 1
    $ftpLayout = $names | Where-Object { $_ -match '(?i)^Layout_Exportacao_APAC.*\.pdf$' } | Select-Object -First 1
    $ftpVer = Get-ApacVersionNumber $ftpExe
    Write-AppLog "Versão no FTP: $ftpExe"

    Update-ProgressWindow 'Comparando versões...' 40
    $update = ($ftpVer -gt $localVer)
    $exePath = $null
    $txtPath = $null
    $layoutPath = $null

    if ($update) {
        Write-AppLog "Atualização disponível: $localName -> $ftpExe" 'OK'
        if (-not $ftpTxt) { throw 'Arquivo LERNOTAS.txt não encontrado no FTP.' }
        $tmp = Join-Path $env:TEMP 'FaturamentoAssist_APAC'
        if (-not (Test-Path -LiteralPath $tmp)) { New-Item -Path $tmp -ItemType Directory -Force | Out-Null }
        try {
            Save-ApacFtpFile -Name $ftpExe -Destination (Join-Path $tmp $ftpExe) -PercentStart 45 -PercentEnd 80
            Update-ProgressWindow "Baixando $ftpTxt..." 85
            Save-ApacFtpFile -Name $ftpTxt -Destination (Join-Path $tmp $ftpTxt) -PercentStart 80 -PercentEnd 85
            if ($ftpLayout) {
                Update-ProgressWindow "Baixando $ftpLayout..." 86
                Save-ApacFtpFile -Name $ftpLayout -Destination (Join-Path $tmp $ftpLayout) -PercentStart 86 -PercentEnd 92
            }
            else { Write-AppLog 'Layout_Exportacao_APAC.pdf não encontrado no FTP.' 'WARN' }
            Update-ProgressWindow 'Gravando arquivos na pasta de versões...' 94
            Copy-Item -LiteralPath (Join-Path $tmp $ftpExe) -Destination $pasta -Force -ErrorAction Stop
            Copy-Item -LiteralPath (Join-Path $tmp $ftpTxt) -Destination $pasta -Force -ErrorAction Stop
            if ($ftpLayout) { Copy-Item -LiteralPath (Join-Path $tmp $ftpLayout) -Destination $pasta -Force -ErrorAction Stop }
            Write-AppLog "Arquivos gravados em $pasta`: $ftpExe, $ftpTxt, $ftpLayout" 'OK'
        }
        finally {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
        $exePath = Join-Path $pasta $ftpExe
        $txtPath = Join-Path $pasta $ftpTxt
        if ($ftpLayout) { $layoutPath = Join-Path $pasta $ftpLayout }
    }
    else {
        Write-AppLog 'Não existe versão recente.' 'WARN'
        $exePath = $localExe.FullName
        $txtFile = Get-ChildItem -LiteralPath $pasta -Filter 'LERNOTAS*.txt' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($txtFile) { $txtPath = $txtFile.FullName }
        else { Write-AppLog 'LERNOTAS.txt não encontrado na pasta de versões.' 'WARN' }
        $layoutFile = Get-ChildItem -LiteralPath $pasta -Filter 'Layout_Exportacao_APAC*.pdf' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($layoutFile) { $layoutPath = $layoutFile.FullName }
    }
    Update-ProgressWindow 'Verificação concluída.' 100
    return [pscustomobject]@{
        Update    = $update
        LocalName = $localName
        FtpName   = $ftpExe
        ExePath   = $exePath
        TxtPath   = $txtPath
        LayoutPath = $layoutPath
    }
}
# ========================================================
# APAC - ENVIO DOS ARQUIVOS PARA C:\temp DAS MAQUINAS
# ========================================================
function Send-ApacFiles {
    param(
        [Parameter(Mandatory)][string[]]$Computers,
        $OwnerWindow = $null
    )
    $files = @()
    foreach ($f in @($script:ApacExePath, $script:ApacTxtPath, $script:ApacLayoutPath)) {
        if (-not [string]::IsNullOrWhiteSpace($f)) {
            if (-not (Test-Path -LiteralPath $f)) { throw "Arquivo de origem não encontrado: $f" }
            $files += $f
        }
    }
    if ($files.Count -eq 0) { throw 'Nenhum arquivo APAC disponível para envio.' }
    Write-AppLog ("Envio APAC iniciado. Arquivos: {0}. Destinos: {1}" -f (($files | ForEach-Object { Split-Path $_ -Leaf }) -join ', '), ($Computers -join ', '))

    $failed = New-Object 'System.Collections.Generic.List[string]'
    $okCount = 0
    Show-ProgressWindow -Title 'ENVIO APAC' -Subtitle ("Máquinas selecionadas: {0}" -f $Computers.Count) -OwnerWindow $OwnerWindow
    try {
        $n = $Computers.Count
        for ($i = 0; $i -lt $n; $i++) {
            $pc = $Computers[$i]
            $pctBase = [int](5 + 90 * $i / $n)
            Update-ProgressWindow ("Verificando acesso a {0} ({1} de {2})..." -f $pc, ($i + 1), $n) $pctBase
            try {
                $root = "\\$pc\C$"
                if (-not (Test-Path -LiteralPath $root)) { throw "Sem acesso a $root" }
                $dest = "$root\temp"
                if (-not (Test-Path -LiteralPath $dest)) {
                    New-Item -Path $dest -ItemType Directory -Force -ErrorAction Stop | Out-Null
                    Write-AppLog "Pasta C:\temp criada em $pc" 'OK'
                }
                for ($j = 0; $j -lt $files.Count; $j++) {
                    $leaf = Split-Path $files[$j] -Leaf
                    $pct = [int](5 + 90 * ($i + ($j / $files.Count)) / $n)
                    Update-ProgressWindow ("Enviando {0} para {1} ({2} de {3})..." -f $leaf, $pc, ($i + 1), $n) $pct
                    Copy-Item -LiteralPath $files[$j] -Destination (Join-Path $dest $leaf) -Force -ErrorAction Stop
                    Write-AppLog ("Copiado para {0}: {1}" -f $pc, $leaf) 'OK'
                }
                $okCount++
            }
            catch {
                $failed.Add($pc)
                Write-AppLog ("Falha no envio para {0}: {1}" -f $pc, $_.Exception.Message) 'ERROR'
            }
        }
        if ($failed.Count -eq 0) {
            Update-ProgressWindow 'Envio APAC concluído com sucesso!' 100
            Write-AppLog ("Envio APAC concluído: {0} máquina(s)." -f $okCount) 'OK'
        }
        else {
            Update-ProgressWindow ("Envio concluído com {0} falha(s)." -f $failed.Count) 100
            Write-AppLog ("Envio APAC concluído com falhas: {0}" -f ($failed -join ', ')) 'WARN'
        }
    }
    finally {
        if ($null -ne $script:ProgressWindow) {
            if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 900 }
            Close-ProgressWindow
        }
    }
    if ($failed.Count -eq 0) {
        [System.Windows.MessageBox]::Show(("Arquivos enviados com sucesso para {0} máquina(s)." -f $okCount), 'APAC',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
    }
    else {
        [System.Windows.MessageBox]::Show(("Enviado para {0} máquina(s). Falha em:`n{1}" -f $okCount, ($failed -join "`n")), 'APAC',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
    }
}
# ========================================================
# APAC - JANELA PRINCIPAL (seleção das máquinas)
# ========================================================
function Show-ApacWindow {
    param([Parameter(Mandatory)]$Info)
    [xml]$ApacXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Instalação APAC" Width="580" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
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
        <Border x:Name="CartaoApac" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <Border.Effect>
                <DropShadowEffect BlurRadius="14" ShadowDepth="2" Opacity="0.30"/>
            </Border.Effect>
            <StackPanel>
                <TextBlock Text="Instalação APAC" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,4"/>
                <TextBlock x:Name="TxtApacInfo" FontSize="11" Foreground="#647184"
                           TextWrapping="Wrap" Margin="0,0,0,12"/>
                <Border Background="White" CornerRadius="8" BorderBrush="#E1E6ED"
                        BorderThickness="1" Padding="12" Margin="0,0,0,10">
                    <StackPanel>
                        <TextBlock Text="MÁQUINAS DE DESTINO" FontSize="11" FontWeight="Bold"
                                   Foreground="#778395" Margin="0,0,0,8"/>
                        <UniformGrid x:Name="GridMaquinas" Columns="3"/>
                    </StackPanel>
                </Border>
                <StackPanel Orientation="Horizontal">
                    <Button x:Name="BtnApacTodas" Content="SELECIONAR TODAS" Width="160"
                            Background="#DDE3EA" Margin="0,0,8,0"/>
                    <Button x:Name="BtnApacNenhuma" Content="DESMARCAR TODAS" Width="150"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
                    <TextBlock Text="Enviar Manualmente" FontSize="13" FontWeight="SemiBold"
                               Foreground="#26364A" VerticalAlignment="Center" Margin="0,0,12,0"/>
                    <Button x:Name="BtnApacManual" Content="INSERIR IP / NOME" Width="140"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,34,0,0">
                    <Button x:Name="BtnApacFechar" Content="FECHAR" Width="90"
                            Background="#DDE3EA" Margin="0,0,10,0"/>
                    <Button x:Name="BtnApacEnvio" Content="ENVIO" Width="110"
                            Background="#087F91" Foreground="White"/>
                </StackPanel>
                <TextBlock x:Name="TxtApacStatus" FontSize="12" FontWeight="SemiBold"
                           Margin="0,14,0,0" TextWrapping="Wrap"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $reader = New-Object System.Xml.XmlNodeReader($ApacXaml)
    $script:ApacDialog = [Windows.Markup.XamlReader]::Load($reader)
    if ($null -ne $Window -and $Window.IsLoaded) { $script:ApacDialog.Owner = $Window }

    $grid = $script:ApacDialog.FindName('GridMaquinas')
    $script:ApacChecks = @()
    foreach ($m in $script:ApacMachines) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $m
        $cb.FontSize = 12
        $cb.Margin = New-Object System.Windows.Thickness(4, 4, 4, 4)
        $cb.Foreground = [System.Windows.Media.Brushes]::DarkSlateGray
        [void]$grid.Children.Add($cb)
        $script:ApacChecks += $cb
    }

    $exeLeaf = if ($Info.ExePath) { Split-Path $Info.ExePath -Leaf } else { '-' }
    $txtLeaf = if ($Info.TxtPath) { Split-Path $Info.TxtPath -Leaf } else { 'não encontrado' }
    $layoutLeaf = if ($Info.LayoutPath) { Split-Path $Info.LayoutPath -Leaf } else { 'layout não encontrado' }
    $script:ApacDialog.FindName('TxtApacInfo').Text = "Arquivos para envio: $exeLeaf  |  $txtLeaf  |  $layoutLeaf"
    $status = $script:ApacDialog.FindName('TxtApacStatus')
    if ($Info.Update) {
        $status.Text = 'Atualização disponível'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(30, 142, 62))
    }
    else {
        $status.Text = 'Não existe versão recente'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(212, 161, 0))
    }

    $script:ApacDialog.FindName('BtnApacTodas').Add_Click({
        foreach ($c in $script:ApacChecks) { $c.IsChecked = $true }
    })
    $script:ApacDialog.FindName('BtnApacNenhuma').Add_Click({
        foreach ($c in $script:ApacChecks) { $c.IsChecked = $false }
    })
    $script:ApacDialog.FindName('BtnApacFechar').Add_Click({ $script:ApacDialog.Close() })
    $script:ApacDialog.FindName('CartaoApac').Add_MouseLeftButtonDown({
        try { $script:ApacDialog.DragMove() } catch { }
    })
    $script:ApacDialog.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) { $sender.Close() }
    })
    # --- Envio manual ---
    $script:ApacDialog.FindName('BtnApacManual').Add_Click({
        Invoke-LoggedAction -FunctionName 'APAC - Envio manual' -Action {
            $typed = Show-ComputerPrompt -Titulo 'Envio manual APAC' -OwnerWindow $script:ApacDialog
            if ([string]::IsNullOrWhiteSpace($typed)) {
                Write-AppLog 'Envio manual APAC cancelado pelo usuário.' 'WARN'
                return
            }
            $id = ConvertTo-MachineId $typed
            if (-not $id) {
                [System.Windows.MessageBox]::Show("Identificação de máquina inválida: '$typed'. Informe um IPv4, fhsfa, fhsfasl ou fhsfaxxx (três números).", 'APAC', 'OK', 'Warning') | Out-Null
                Write-AppLog "Identificação de máquina inválida (envio manual APAC): $typed" 'ERROR'
                return
            }
            $script:ApacDialog.IsEnabled = $false
            try { Send-ApacFiles -Computers @($id) -OwnerWindow $script:ApacDialog }
            finally { $script:ApacDialog.IsEnabled = $true }
        }
    })
    # --- Envio das selecionadas ---
    $script:ApacDialog.FindName('BtnApacEnvio').Add_Click({
        Invoke-LoggedAction -FunctionName 'APAC - Envio' -Action {
            $selected = @($script:ApacChecks | Where-Object { $_.IsChecked } | ForEach-Object { [string]$_.Content })
            if ($selected.Count -eq 0) {
                [System.Windows.MessageBox]::Show('Selecione ao menos uma máquina.', 'APAC', 'OK', 'Warning') | Out-Null
                Write-AppLog 'Envio APAC sem máquinas selecionadas.' 'WARN'
                return
            }
            $script:ApacDialog.IsEnabled = $false
            try { Send-ApacFiles -Computers $selected -OwnerWindow $script:ApacDialog }
            finally { $script:ApacDialog.IsEnabled = $true }
        }
    })
    $script:ApacDialog.Add_Closed({ $script:ApacDialog = $null })
    Write-AppLog ("Janela Instalação APAC aberta. Status: {0}" -f $status.Text) 'OK'
    $null = $script:ApacDialog.ShowDialog()
    Write-AppLog 'Janela Instalação APAC fechada.'
}
# ========================================================
# APAC - ENTRADA (botão): barra de progresso -> popup
# ========================================================
function Install-Apac {
    Invoke-LoggedAction -FunctionName 'APAC' -Action {
        $info = $null
        Show-ProgressWindow -Title 'APAC' -Subtitle 'Verificando versão no FTP do DATASUS...'
        try {
            $info = Get-ApacUpdateInfo
            $script:ApacExePath = $info.ExePath
            $script:ApacTxtPath = $info.TxtPath
            $script:ApacLayoutPath = $info.LayoutPath
        }
        finally {
            if ($null -ne $script:ProgressWindow) {
                if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 600 }
                Close-ProgressWindow
            }
        }
        Show-ApacWindow -Info $info
    }
}
# ========================================================
# BPA - CONFIGURACOES
# ========================================================
$script:BpaFtpUrl = 'ftp://arpoador.datasus.gov.br/siasus/BPA/'
$script:BpaFolder = '\\10.0.12.68\c$\temp\Faturamento\bpa'
$script:BpaMachines = @(
    'fhsfa664','fhsfa631','fhsfa297','fhsfa478','fhsfa565','fhsfa548',
    'fhsfa009','fhsfa564','fhsfa412','fhsfa253','fhsfa310','fhsfa195',
    'fhsfa014','fhsfa012','fhsfa413','fhsfa089','fhsfa161','fhsfa191',
    'fhsfa524','fhsfa740','fhsfa739','fhsfa738','fhsfa623'
)
$script:BpaExePath = $null
$script:BpaTxtPath = $null
$script:BpaLayoutPath = $null
$script:BpaDialog = $null
$script:BpaChecks = @()
# ========================================================
# BPA - NUMERO DA VERSAO A PARTIR DO NOME (BPAMAG_0403.exe -> 403)
# ========================================================
function Get-BpaVersionNumber {
    param([string]$Name)
    if ($Name -match '(?i)^BPAMAG\D*(\d+)') { return [long]$Matches[1] }
    return [long]0
}
# ========================================================
# BPA - FTP (listagem e download, anonimo)
# ========================================================
function New-BpaFtpRequest {
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$Method)
    $req = [System.Net.FtpWebRequest]::Create($Url)
    $req.Method = $Method
    $req.UseBinary = $true
    $req.UsePassive = $true
    $req.KeepAlive = $false
    $req.Proxy = $null
    $req.Timeout = 30000
    $req.ReadWriteTimeout = 30000
    $req.Credentials = New-Object System.Net.NetworkCredential('anonymous', 'anonymous@faturamento')
    return $req
}
function Get-BpaFtpList {
    $req = New-BpaFtpRequest -Url $script:BpaFtpUrl -Method ([System.Net.WebRequestMethods+Ftp]::ListDirectory)
    $resp = $req.GetResponse()
    try {
        $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
        try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
    }
    finally { $resp.Close() }
    $names = @()
    foreach ($line in ($text -split "\r?\n")) {
        $n = ($line.Trim() -replace '^.*/', '')
        if (-not [string]::IsNullOrWhiteSpace($n)) { $names += $n }
    }
    return $names
}
function Save-BpaFtpFile {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Destination,
        [int]$PercentStart = 0,
        [int]$PercentEnd = 100
    )
    $url = $script:BpaFtpUrl.TrimEnd('/') + '/' + [System.Uri]::EscapeDataString($Name)
    $size = -1
    try {
        $sizeReq = New-BpaFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::GetFileSize)
        $sizeResp = $sizeReq.GetResponse()
        $size = [long]$sizeResp.ContentLength
        $sizeResp.Close()
    }
    catch { $size = -1 }
    $req = New-BpaFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::DownloadFile)
    $resp = $req.GetResponse()
    $inStream = $resp.GetResponseStream()
    $outStream = [System.IO.File]::Create($Destination)
    try {
        $buffer = New-Object byte[] 65536
        $total = [long]0
        $lastPercent = -1
        while (($read = $inStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $outStream.Write($buffer, 0, $read)
            $total += $read
            if ($size -gt 0) {
                $p = [int]($PercentStart + (($PercentEnd - $PercentStart) * [Math]::Min(1.0, $total / $size)))
                if ($p -ne $lastPercent) {
                    $lastPercent = $p
                    Update-ProgressWindow ("Baixando {0} ({1:N0} KB)..." -f $Name, ($total / 1KB)) $p -NoLog
                }
            }
        }
    }
    finally {
        $outStream.Close()
        $inStream.Close()
        $resp.Close()
    }
    Write-AppLog ("Download concluído: {0} ({1:N0} bytes)" -f $Name, $total) 'OK'
}
# ========================================================
# BPA - VERIFICA VERSAO (pasta de rede x FTP) E BAIXA SE MAIS RECENTE
# ========================================================
function Get-BpaUpdateInfo {
    $pasta = $script:BpaFolder
    Update-ProgressWindow 'Acessando a pasta de versões BPA...' 5
    if (-not (Test-Path -LiteralPath $pasta)) {
        Write-AppLog "Pasta $pasta não existe. Tentando criar." 'WARN'
        try { New-Item -Path $pasta -ItemType Directory -Force -ErrorAction Stop | Out-Null }
        catch { throw "Não foi possível acessar/criar a pasta: $pasta ($($_.Exception.Message))" }
    }

    Update-ProgressWindow 'Lendo a versão atual da pasta...' 15
    $localExe = Get-ChildItem -LiteralPath $pasta -Filter 'BPAMAG*.exe' -File -ErrorAction SilentlyContinue |
        Sort-Object { Get-BpaVersionNumber $_.Name } -Descending | Select-Object -First 1
    $localVer = if ($localExe) { Get-BpaVersionNumber $localExe.Name } else { [long]-1 }
    $localName = if ($localExe) { $localExe.Name } else { 'nenhuma' }
    Write-AppLog "Versão na pasta: $localName"

    Update-ProgressWindow 'Consultando o FTP do DATASUS...' 30
    $names = @(Get-BpaFtpList)
    Write-AppLog ("FTP listado: {0} itens." -f $names.Count)
    $ftpExe = $names | Where-Object { $_ -match '(?i)^BPAMAG.*\.exe$' } |
        Sort-Object { Get-BpaVersionNumber $_ } -Descending | Select-Object -First 1
    if (-not $ftpExe) { throw 'Nenhum arquivo BPAMAG*.exe encontrado no FTP.' }
    $ftpTxt = $names | Where-Object { $_ -match '(?i)^BPA_LEIAME.*\.txt$' } | Select-Object -First 1
    $ftpLayout = $names | Where-Object { $_ -match '(?i)^Layout_Exportacao_BPA.*\.pdf$' } | Select-Object -First 1
    $ftpVer = Get-BpaVersionNumber $ftpExe
    Write-AppLog "Versão no FTP: $ftpExe"

    Update-ProgressWindow 'Comparando versões...' 40
    $update = ($ftpVer -gt $localVer)
    $exePath = $null
    $txtPath = $null
    $layoutPath = $null

    if ($update) {
        Write-AppLog "Atualização disponível: $localName -> $ftpExe" 'OK'
        if (-not $ftpTxt) { throw 'Arquivo BPA_LEIAME.txt não encontrado no FTP.' }
        $tmp = Join-Path $env:TEMP 'FaturamentoAssist_BPA'
        if (-not (Test-Path -LiteralPath $tmp)) { New-Item -Path $tmp -ItemType Directory -Force | Out-Null }
        try {
            Save-BpaFtpFile -Name $ftpExe -Destination (Join-Path $tmp $ftpExe) -PercentStart 45 -PercentEnd 80
            Update-ProgressWindow "Baixando $ftpTxt..." 85
            Save-BpaFtpFile -Name $ftpTxt -Destination (Join-Path $tmp $ftpTxt) -PercentStart 80 -PercentEnd 85
            if ($ftpLayout) {
                Update-ProgressWindow "Baixando $ftpLayout..." 86
                Save-BpaFtpFile -Name $ftpLayout -Destination (Join-Path $tmp $ftpLayout) -PercentStart 86 -PercentEnd 92
            }
            else { Write-AppLog 'Layout_Exportacao_BPA.pdf não encontrado no FTP.' 'WARN' }
            Update-ProgressWindow 'Gravando arquivos na pasta de versões...' 94
            Copy-Item -LiteralPath (Join-Path $tmp $ftpExe) -Destination $pasta -Force -ErrorAction Stop
            Copy-Item -LiteralPath (Join-Path $tmp $ftpTxt) -Destination $pasta -Force -ErrorAction Stop
            if ($ftpLayout) { Copy-Item -LiteralPath (Join-Path $tmp $ftpLayout) -Destination $pasta -Force -ErrorAction Stop }
            Write-AppLog "Arquivos gravados em $pasta`: $ftpExe, $ftpTxt, $ftpLayout" 'OK'
        }
        finally {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
        $exePath = Join-Path $pasta $ftpExe
        $txtPath = Join-Path $pasta $ftpTxt
        if ($ftpLayout) { $layoutPath = Join-Path $pasta $ftpLayout }
    }
    else {
        Write-AppLog 'Não existe versão recente.' 'WARN'
        $exePath = $localExe.FullName
        $txtFile = Get-ChildItem -LiteralPath $pasta -Filter 'BPA_LEIAME*.txt' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($txtFile) { $txtPath = $txtFile.FullName }
        else { Write-AppLog 'BPA_LEIAME.txt não encontrado na pasta de versões.' 'WARN' }
        $layoutFile = Get-ChildItem -LiteralPath $pasta -Filter 'Layout_Exportacao_BPA*.pdf' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($layoutFile) { $layoutPath = $layoutFile.FullName }
    }
    Update-ProgressWindow 'Verificação concluída.' 100
    return [pscustomobject]@{
        Update    = $update
        LocalName = $localName
        FtpName   = $ftpExe
        ExePath   = $exePath
        TxtPath   = $txtPath
        LayoutPath = $layoutPath
    }
}
# ========================================================
# BPA - ENVIO DOS ARQUIVOS PARA C:\temp DAS MAQUINAS
# ========================================================
function Send-BpaFiles {
    param(
        [Parameter(Mandatory)][string[]]$Computers,
        $OwnerWindow = $null
    )
    $files = @()
    foreach ($f in @($script:BpaExePath, $script:BpaTxtPath, $script:BpaLayoutPath)) {
        if (-not [string]::IsNullOrWhiteSpace($f)) {
            if (-not (Test-Path -LiteralPath $f)) { throw "Arquivo de origem não encontrado: $f" }
            $files += $f
        }
    }
    if ($files.Count -eq 0) { throw 'Nenhum arquivo BPA disponível para envio.' }
    Write-AppLog ("Envio BPA iniciado. Arquivos: {0}. Destinos: {1}" -f (($files | ForEach-Object { Split-Path $_ -Leaf }) -join ', '), ($Computers -join ', '))

    $failed = New-Object 'System.Collections.Generic.List[string]'
    $okCount = 0
    Show-ProgressWindow -Title 'ENVIO BPA' -Subtitle ("Máquinas selecionadas: {0}" -f $Computers.Count) -OwnerWindow $OwnerWindow
    try {
        $n = $Computers.Count
        for ($i = 0; $i -lt $n; $i++) {
            $pc = $Computers[$i]
            $pctBase = [int](5 + 90 * $i / $n)
            Update-ProgressWindow ("Verificando acesso a {0} ({1} de {2})..." -f $pc, ($i + 1), $n) $pctBase
            try {
                $root = "\\$pc\C$"
                if (-not (Test-Path -LiteralPath $root)) { throw "Sem acesso a $root" }
                $dest = "$root\temp"
                if (-not (Test-Path -LiteralPath $dest)) {
                    New-Item -Path $dest -ItemType Directory -Force -ErrorAction Stop | Out-Null
                    Write-AppLog "Pasta C:\temp criada em $pc" 'OK'
                }
                for ($j = 0; $j -lt $files.Count; $j++) {
                    $leaf = Split-Path $files[$j] -Leaf
                    $pct = [int](5 + 90 * ($i + ($j / $files.Count)) / $n)
                    Update-ProgressWindow ("Enviando {0} para {1} ({2} de {3})..." -f $leaf, $pc, ($i + 1), $n) $pct
                    Copy-Item -LiteralPath $files[$j] -Destination (Join-Path $dest $leaf) -Force -ErrorAction Stop
                    Write-AppLog ("Copiado para {0}: {1}" -f $pc, $leaf) 'OK'
                }
                $okCount++
            }
            catch {
                $failed.Add($pc)
                Write-AppLog ("Falha no envio para {0}: {1}" -f $pc, $_.Exception.Message) 'ERROR'
            }
        }
        if ($failed.Count -eq 0) {
            Update-ProgressWindow 'Envio BPA concluído com sucesso!' 100
            Write-AppLog ("Envio BPA concluído: {0} máquina(s)." -f $okCount) 'OK'
        }
        else {
            Update-ProgressWindow ("Envio concluído com {0} falha(s)." -f $failed.Count) 100
            Write-AppLog ("Envio BPA concluído com falhas: {0}" -f ($failed -join ', ')) 'WARN'
        }
    }
    finally {
        if ($null -ne $script:ProgressWindow) {
            if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 900 }
            Close-ProgressWindow
        }
    }
    if ($failed.Count -eq 0) {
        [System.Windows.MessageBox]::Show(("Arquivos enviados com sucesso para {0} máquina(s)." -f $okCount), 'BPA',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
    }
    else {
        [System.Windows.MessageBox]::Show(("Enviado para {0} máquina(s). Falha em:`n{1}" -f $okCount, ($failed -join "`n")), 'BPA',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
    }
}
# ========================================================
# BPA - JANELA PRINCIPAL (seleção das máquinas)
# ========================================================
function Show-BpaWindow {
    param([Parameter(Mandatory)]$Info)
    [xml]$BpaXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Instalação BPA" Width="580" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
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
        <Border x:Name="CartaoBpa" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <Border.Effect>
                <DropShadowEffect BlurRadius="14" ShadowDepth="2" Opacity="0.30"/>
            </Border.Effect>
            <StackPanel>
                <TextBlock Text="Instalação BPA" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,4"/>
                <TextBlock x:Name="TxtBpaInfo" FontSize="11" Foreground="#647184"
                           TextWrapping="Wrap" Margin="0,0,0,12"/>
                <Border Background="White" CornerRadius="8" BorderBrush="#E1E6ED"
                        BorderThickness="1" Padding="12" Margin="0,0,0,10">
                    <StackPanel>
                        <TextBlock Text="MÁQUINAS DE DESTINO" FontSize="11" FontWeight="Bold"
                                   Foreground="#778395" Margin="0,0,0,8"/>
                        <UniformGrid x:Name="GridMaquinas" Columns="3"/>
                    </StackPanel>
                </Border>
                <StackPanel Orientation="Horizontal">
                    <Button x:Name="BtnBpaTodas" Content="SELECIONAR TODAS" Width="160"
                            Background="#DDE3EA" Margin="0,0,8,0"/>
                    <Button x:Name="BtnBpaNenhuma" Content="DESMARCAR TODAS" Width="150"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
                    <TextBlock Text="Enviar Manualmente" FontSize="13" FontWeight="SemiBold"
                               Foreground="#26364A" VerticalAlignment="Center" Margin="0,0,12,0"/>
                    <Button x:Name="BtnBpaManual" Content="INSERIR IP / NOME" Width="140"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,34,0,0">
                    <Button x:Name="BtnBpaFechar" Content="FECHAR" Width="90"
                            Background="#DDE3EA" Margin="0,0,10,0"/>
                    <Button x:Name="BtnBpaEnvio" Content="ENVIO" Width="110"
                            Background="#087F91" Foreground="White"/>
                </StackPanel>
                <TextBlock x:Name="TxtBpaStatus" FontSize="12" FontWeight="SemiBold"
                           Margin="0,14,0,0" TextWrapping="Wrap"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $reader = New-Object System.Xml.XmlNodeReader($BpaXaml)
    $script:BpaDialog = [Windows.Markup.XamlReader]::Load($reader)
    if ($null -ne $Window -and $Window.IsLoaded) { $script:BpaDialog.Owner = $Window }

    $grid = $script:BpaDialog.FindName('GridMaquinas')
    $script:BpaChecks = @()
    foreach ($m in $script:BpaMachines) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $m
        $cb.FontSize = 12
        $cb.Margin = New-Object System.Windows.Thickness(4, 4, 4, 4)
        $cb.Foreground = [System.Windows.Media.Brushes]::DarkSlateGray
        [void]$grid.Children.Add($cb)
        $script:BpaChecks += $cb
    }

    $exeLeaf = if ($Info.ExePath) { Split-Path $Info.ExePath -Leaf } else { '-' }
    $txtLeaf = if ($Info.TxtPath) { Split-Path $Info.TxtPath -Leaf } else { 'não encontrado' }
    $layoutLeaf = if ($Info.LayoutPath) { Split-Path $Info.LayoutPath -Leaf } else { 'layout não encontrado' }
    $script:BpaDialog.FindName('TxtBpaInfo').Text = "Arquivos para envio: $exeLeaf  |  $txtLeaf  |  $layoutLeaf"
    $status = $script:BpaDialog.FindName('TxtBpaStatus')
    if ($Info.Update) {
        $status.Text = 'Atualização disponível'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(30, 142, 62))
    }
    else {
        $status.Text = 'Não existe versão recente'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(212, 161, 0))
    }

    $script:BpaDialog.FindName('BtnBpaTodas').Add_Click({
        foreach ($c in $script:BpaChecks) { $c.IsChecked = $true }
    })
    $script:BpaDialog.FindName('BtnBpaNenhuma').Add_Click({
        foreach ($c in $script:BpaChecks) { $c.IsChecked = $false }
    })
    $script:BpaDialog.FindName('BtnBpaFechar').Add_Click({ $script:BpaDialog.Close() })
    $script:BpaDialog.FindName('CartaoBpa').Add_MouseLeftButtonDown({
        try { $script:BpaDialog.DragMove() } catch { }
    })
    $script:BpaDialog.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) { $sender.Close() }
    })
    # --- Envio manual ---
    $script:BpaDialog.FindName('BtnBpaManual').Add_Click({
        Invoke-LoggedAction -FunctionName 'BPA - Envio manual' -Action {
            $typed = Show-ComputerPrompt -Titulo 'Envio manual BPA' -OwnerWindow $script:BpaDialog
            if ([string]::IsNullOrWhiteSpace($typed)) {
                Write-AppLog 'Envio manual BPA cancelado pelo usuário.' 'WARN'
                return
            }
            $id = ConvertTo-MachineId $typed
            if (-not $id) {
                [System.Windows.MessageBox]::Show("Identificação de máquina inválida: '$typed'. Informe um IPv4, fhsfa, fhsfasl ou fhsfaxxx (três números).", 'BPA', 'OK', 'Warning') | Out-Null
                Write-AppLog "Identificação de máquina inválida (envio manual BPA): $typed" 'ERROR'
                return
            }
            $script:BpaDialog.IsEnabled = $false
            try { Send-BpaFiles -Computers @($id) -OwnerWindow $script:BpaDialog }
            finally { $script:BpaDialog.IsEnabled = $true }
        }
    })
    # --- Envio das selecionadas ---
    $script:BpaDialog.FindName('BtnBpaEnvio').Add_Click({
        Invoke-LoggedAction -FunctionName 'BPA - Envio' -Action {
            $selected = @($script:BpaChecks | Where-Object { $_.IsChecked } | ForEach-Object { [string]$_.Content })
            if ($selected.Count -eq 0) {
                [System.Windows.MessageBox]::Show('Selecione ao menos uma máquina.', 'BPA', 'OK', 'Warning') | Out-Null
                Write-AppLog 'Envio BPA sem máquinas selecionadas.' 'WARN'
                return
            }
            $script:BpaDialog.IsEnabled = $false
            try { Send-BpaFiles -Computers $selected -OwnerWindow $script:BpaDialog }
            finally { $script:BpaDialog.IsEnabled = $true }
        }
    })
    $script:BpaDialog.Add_Closed({ $script:BpaDialog = $null })
    Write-AppLog ("Janela Instalação BPA aberta. Status: {0}" -f $status.Text) 'OK'
    $null = $script:BpaDialog.ShowDialog()
    Write-AppLog 'Janela Instalação BPA fechada.'
}
# ========================================================
# BPA - ENTRADA (botão): barra de progresso -> popup
# ========================================================
function Install-Bpa {
    Invoke-LoggedAction -FunctionName 'BPA' -Action {
        $info = $null
        Show-ProgressWindow -Title 'BPA' -Subtitle 'Verificando versão no FTP do DATASUS...'
        try {
            $info = Get-BpaUpdateInfo
            $script:BpaExePath = $info.ExePath
            $script:BpaTxtPath = $info.TxtPath
            $script:BpaLayoutPath = $info.LayoutPath
        }
        finally {
            if ($null -ne $script:ProgressWindow) {
                if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 600 }
                Close-ProgressWindow
            }
        }
        Show-BpaWindow -Info $info
    }
}
# ========================================================
# SISAIH - CONFIGURACOES
# ========================================================
$script:SisaihFtpUrl = 'ftp://ftp2.datasus.gov.br/public/sistemas/dsweb/SIHD/Programas/'
$script:SisaihFolder = '\\10.0.12.68\c$\temp\Faturamento\sisaih'
$script:SisaihMachines = @(
    'fhsfa664','fhsfa631','fhsfa297','fhsfa478','fhsfa565','fhsfa548',
    'fhsfa009','fhsfa564','fhsfa412','fhsfa253','fhsfa310','fhsfa195',
    'fhsfa014','fhsfa012','fhsfa413','fhsfa089','fhsfa161','fhsfa191',
    'fhsfa524','fhsfa740','fhsfa739','fhsfa738','fhsfa623'
)
$script:SisaihExePath = $null
$script:SisaihTxtPath = $null
$script:SisaihDialog = $null
$script:SisaihChecks = @()
# ========================================================
# SISAIH - NUMERO DA VERSAO A PARTIR DO NOME (sisaih01_ver0403.exe -> 403)
# ========================================================
function Get-SisaihVersionNumber {
    param([string]$Name)
    $core = $Name -replace '(?i)^sisaih01_ver', '' -replace '(?i)\.exe$', ''
    $groups = @([regex]::Matches($core, '\d+') | Select-Object -First 3)
    if ($groups.Count -eq 0) { return [decimal]0 }
    $s = ''
    foreach ($g in $groups) {
        $v = $g.Value.PadLeft(8, '0')
        $s += $v.Substring($v.Length - 8)
    }
    return [decimal]$s
}
# ========================================================
# SISAIH - FTP (listagem e download, anonimo)
# ========================================================
function New-SisaihFtpRequest {
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$Method)
    $req = [System.Net.FtpWebRequest]::Create($Url)
    $req.Method = $Method
    $req.UseBinary = $true
    $req.UsePassive = $true
    $req.KeepAlive = $false
    $req.Proxy = $null
    $req.Timeout = 30000
    $req.ReadWriteTimeout = 30000
    $req.Credentials = New-Object System.Net.NetworkCredential('anonymous', 'anonymous@faturamento')
    return $req
}
function Get-SisaihFtpList {
    $req = New-SisaihFtpRequest -Url $script:SisaihFtpUrl -Method ([System.Net.WebRequestMethods+Ftp]::ListDirectory)
    $resp = $req.GetResponse()
    try {
        $sr = New-Object System.IO.StreamReader($resp.GetResponseStream())
        try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
    }
    finally { $resp.Close() }
    $names = @()
    foreach ($line in ($text -split "\r?\n")) {
        $n = ($line.Trim() -replace '^.*/', '')
        if (-not [string]::IsNullOrWhiteSpace($n)) { $names += $n }
    }
    return $names
}
function Save-SisaihFtpFile {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Destination,
        [int]$PercentStart = 0,
        [int]$PercentEnd = 100
    )
    $url = $script:SisaihFtpUrl.TrimEnd('/') + '/' + [System.Uri]::EscapeDataString($Name)
    $size = -1
    try {
        $sizeReq = New-SisaihFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::GetFileSize)
        $sizeResp = $sizeReq.GetResponse()
        $size = [long]$sizeResp.ContentLength
        $sizeResp.Close()
    }
    catch { $size = -1 }
    $req = New-SisaihFtpRequest -Url $url -Method ([System.Net.WebRequestMethods+Ftp]::DownloadFile)
    $resp = $req.GetResponse()
    $inStream = $resp.GetResponseStream()
    $outStream = [System.IO.File]::Create($Destination)
    try {
        $buffer = New-Object byte[] 65536
        $total = [long]0
        $lastPercent = -1
        while (($read = $inStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $outStream.Write($buffer, 0, $read)
            $total += $read
            if ($size -gt 0) {
                $p = [int]($PercentStart + (($PercentEnd - $PercentStart) * [Math]::Min(1.0, $total / $size)))
                if ($p -ne $lastPercent) {
                    $lastPercent = $p
                    Update-ProgressWindow ("Baixando {0} ({1:N0} KB)..." -f $Name, ($total / 1KB)) $p -NoLog
                }
            }
        }
    }
    finally {
        $outStream.Close()
        $inStream.Close()
        $resp.Close()
    }
    Write-AppLog ("Download concluído: {0} ({1:N0} bytes)" -f $Name, $total) 'OK'
}
# ========================================================
# SISAIH - VERIFICA VERSAO (pasta de rede x FTP) E BAIXA SE MAIS RECENTE
# ========================================================
function Get-SisaihUpdateInfo {
    $pasta = $script:SisaihFolder
    Update-ProgressWindow 'Acessando a pasta de versões SISAIH...' 5
    if (-not (Test-Path -LiteralPath $pasta)) {
        Write-AppLog "Pasta $pasta não existe. Tentando criar." 'WARN'
        try { New-Item -Path $pasta -ItemType Directory -Force -ErrorAction Stop | Out-Null }
        catch { throw "Não foi possível acessar/criar a pasta: $pasta ($($_.Exception.Message))" }
    }

    Update-ProgressWindow 'Lendo a versão atual da pasta...' 15
    $localExe = Get-ChildItem -LiteralPath $pasta -Filter 'sisaih01_ver*.exe' -File -ErrorAction SilentlyContinue |
        Sort-Object { Get-SisaihVersionNumber $_.Name } -Descending | Select-Object -First 1
    $localVer = if ($localExe) { Get-SisaihVersionNumber $localExe.Name } else { [long]-1 }
    $localName = if ($localExe) { $localExe.Name } else { 'nenhuma' }
    Write-AppLog "Versão na pasta: $localName"

    Update-ProgressWindow 'Consultando o FTP do DATASUS...' 30
    $names = @(Get-SisaihFtpList)
    Write-AppLog ("FTP listado: {0} itens." -f $names.Count)
    $ftpExe = $names | Where-Object { $_ -match '(?i)^sisaih01_ver.*\.exe$' } |
        Sort-Object { Get-SisaihVersionNumber $_ } -Descending | Select-Object -First 1
    if (-not $ftpExe) { throw 'Nenhum arquivo sisaih01_ver*.exe encontrado no FTP.' }
    $ftpTxt = $names | Where-Object { $_ -match '(?i)^sisaih01_leiame.*\.txt$' } | Select-Object -First 1
    $ftpVer = Get-SisaihVersionNumber $ftpExe
    Write-AppLog "Versão no FTP: $ftpExe"

    Update-ProgressWindow 'Comparando versões...' 40
    $update = ($ftpVer -gt $localVer)
    $exePath = $null
    $txtPath = $null

    if ($update) {
        Write-AppLog "Atualização disponível: $localName -> $ftpExe" 'OK'
        if (-not $ftpTxt) { throw 'Arquivo sisaih01_leiame.txt não encontrado no FTP.' }
        $tmp = Join-Path $env:TEMP 'FaturamentoAssist_SISAIH'
        if (-not (Test-Path -LiteralPath $tmp)) { New-Item -Path $tmp -ItemType Directory -Force | Out-Null }
        try {
            Save-SisaihFtpFile -Name $ftpExe -Destination (Join-Path $tmp $ftpExe) -PercentStart 45 -PercentEnd 80
            Update-ProgressWindow "Baixando $ftpTxt..." 85
            Save-SisaihFtpFile -Name $ftpTxt -Destination (Join-Path $tmp $ftpTxt) -PercentStart 80 -PercentEnd 90
            Update-ProgressWindow 'Gravando arquivos na pasta de versões...' 94
            Copy-Item -LiteralPath (Join-Path $tmp $ftpExe) -Destination $pasta -Force -ErrorAction Stop
            Copy-Item -LiteralPath (Join-Path $tmp $ftpTxt) -Destination $pasta -Force -ErrorAction Stop
            Write-AppLog "Arquivos gravados em $pasta`: $ftpExe, $ftpTxt" 'OK'
        }
        finally {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
        $exePath = Join-Path $pasta $ftpExe
        $txtPath = Join-Path $pasta $ftpTxt
    }
    else {
        Write-AppLog 'Não existe versão recente.' 'WARN'
        $exePath = $localExe.FullName
        $txtFile = Get-ChildItem -LiteralPath $pasta -Filter 'sisaih01_leiame*.txt' -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($txtFile) { $txtPath = $txtFile.FullName }
        else { Write-AppLog 'sisaih01_leiame.txt não encontrado na pasta de versões.' 'WARN' }
    }
    Update-ProgressWindow 'Verificação concluída.' 100
    return [pscustomobject]@{
        Update    = $update
        LocalName = $localName
        FtpName   = $ftpExe
        ExePath   = $exePath
        TxtPath   = $txtPath
    }
}
# ========================================================
# SISAIH - ENVIO DOS ARQUIVOS PARA C:\temp DAS MAQUINAS
# ========================================================
function Send-SisaihFiles {
    param(
        [Parameter(Mandatory)][string[]]$Computers,
        $OwnerWindow = $null
    )
    $files = @()
    foreach ($f in @($script:SisaihExePath, $script:SisaihTxtPath)) {
        if (-not [string]::IsNullOrWhiteSpace($f)) {
            if (-not (Test-Path -LiteralPath $f)) { throw "Arquivo de origem não encontrado: $f" }
            $files += $f
        }
    }
    if ($files.Count -eq 0) { throw 'Nenhum arquivo SISAIH disponível para envio.' }
    Write-AppLog ("Envio SISAIH iniciado. Arquivos: {0}. Destinos: {1}" -f (($files | ForEach-Object { Split-Path $_ -Leaf }) -join ', '), ($Computers -join ', '))

    $failed = New-Object 'System.Collections.Generic.List[string]'
    $okCount = 0
    Show-ProgressWindow -Title 'ENVIO SISAIH' -Subtitle ("Máquinas selecionadas: {0}" -f $Computers.Count) -OwnerWindow $OwnerWindow
    try {
        $n = $Computers.Count
        for ($i = 0; $i -lt $n; $i++) {
            $pc = $Computers[$i]
            $pctBase = [int](5 + 90 * $i / $n)
            Update-ProgressWindow ("Verificando acesso a {0} ({1} de {2})..." -f $pc, ($i + 1), $n) $pctBase
            try {
                $root = "\\$pc\C$"
                if (-not (Test-Path -LiteralPath $root)) { throw "Sem acesso a $root" }
                $dest = "$root\temp"
                if (-not (Test-Path -LiteralPath $dest)) {
                    New-Item -Path $dest -ItemType Directory -Force -ErrorAction Stop | Out-Null
                    Write-AppLog "Pasta C:\temp criada em $pc" 'OK'
                }
                for ($j = 0; $j -lt $files.Count; $j++) {
                    $leaf = Split-Path $files[$j] -Leaf
                    $pct = [int](5 + 90 * ($i + ($j / $files.Count)) / $n)
                    Update-ProgressWindow ("Enviando {0} para {1} ({2} de {3})..." -f $leaf, $pc, ($i + 1), $n) $pct
                    Copy-Item -LiteralPath $files[$j] -Destination (Join-Path $dest $leaf) -Force -ErrorAction Stop
                    Write-AppLog ("Copiado para {0}: {1}" -f $pc, $leaf) 'OK'
                }
                $okCount++
            }
            catch {
                $failed.Add($pc)
                Write-AppLog ("Falha no envio para {0}: {1}" -f $pc, $_.Exception.Message) 'ERROR'
            }
        }
        if ($failed.Count -eq 0) {
            Update-ProgressWindow 'Envio SISAIH concluído com sucesso!' 100
            Write-AppLog ("Envio SISAIH concluído: {0} máquina(s)." -f $okCount) 'OK'
        }
        else {
            Update-ProgressWindow ("Envio concluído com {0} falha(s)." -f $failed.Count) 100
            Write-AppLog ("Envio SISAIH concluído com falhas: {0}" -f ($failed -join ', ')) 'WARN'
        }
    }
    finally {
        if ($null -ne $script:ProgressWindow) {
            if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 900 }
            Close-ProgressWindow
        }
    }
    if ($failed.Count -eq 0) {
        [System.Windows.MessageBox]::Show(("Arquivos enviados com sucesso para {0} máquina(s)." -f $okCount), 'SISAIH',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
    }
    else {
        [System.Windows.MessageBox]::Show(("Enviado para {0} máquina(s). Falha em:`n{1}" -f $okCount, ($failed -join "`n")), 'SISAIH',
            [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
    }
}
# ========================================================
# SISAIH - JANELA PRINCIPAL (seleção das máquinas)
# ========================================================
function Show-SisaihWindow {
    param([Parameter(Mandatory)]$Info)
    [xml]$SisaihXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Instalação SISAIH" Width="580" SizeToContent="Height"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" FontFamily="Segoe UI">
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
        <Border x:Name="CartaoSisaih" Background="#F1F4F8" CornerRadius="13"
                BorderBrush="#D5DCE5" BorderThickness="1" Padding="20">
            <Border.Effect>
                <DropShadowEffect BlurRadius="14" ShadowDepth="2" Opacity="0.30"/>
            </Border.Effect>
            <StackPanel>
                <TextBlock Text="Instalação SISAIH" FontSize="17" FontWeight="Bold"
                           Foreground="#26364A" Margin="0,0,0,4"/>
                <TextBlock x:Name="TxtSisaihInfo" FontSize="11" Foreground="#647184"
                           TextWrapping="Wrap" Margin="0,0,0,12"/>
                <Border Background="White" CornerRadius="8" BorderBrush="#E1E6ED"
                        BorderThickness="1" Padding="12" Margin="0,0,0,10">
                    <StackPanel>
                        <TextBlock Text="MÁQUINAS DE DESTINO" FontSize="11" FontWeight="Bold"
                                   Foreground="#778395" Margin="0,0,0,8"/>
                        <UniformGrid x:Name="GridMaquinas" Columns="3"/>
                    </StackPanel>
                </Border>
                <StackPanel Orientation="Horizontal">
                    <Button x:Name="BtnSisaihTodas" Content="SELECIONAR TODAS" Width="160"
                            Background="#DDE3EA" Margin="0,0,8,0"/>
                    <Button x:Name="BtnSisaihNenhuma" Content="DESMARCAR TODAS" Width="150"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
                    <TextBlock Text="Enviar Manualmente" FontSize="13" FontWeight="SemiBold"
                               Foreground="#26364A" VerticalAlignment="Center" Margin="0,0,12,0"/>
                    <Button x:Name="BtnSisaihManual" Content="INSERIR IP / NOME" Width="140"
                            Background="#DDE3EA"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,34,0,0">
                    <Button x:Name="BtnSisaihFechar" Content="FECHAR" Width="90"
                            Background="#DDE3EA" Margin="0,0,10,0"/>
                    <Button x:Name="BtnSisaihEnvio" Content="ENVIO" Width="110"
                            Background="#087F91" Foreground="White"/>
                </StackPanel>
                <TextBlock x:Name="TxtSisaihStatus" FontSize="12" FontWeight="SemiBold"
                           Margin="0,14,0,0" TextWrapping="Wrap"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
'@
    $reader = New-Object System.Xml.XmlNodeReader($SisaihXaml)
    $script:SisaihDialog = [Windows.Markup.XamlReader]::Load($reader)
    if ($null -ne $Window -and $Window.IsLoaded) { $script:SisaihDialog.Owner = $Window }

    $grid = $script:SisaihDialog.FindName('GridMaquinas')
    $script:SisaihChecks = @()
    foreach ($m in $script:SisaihMachines) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $m
        $cb.FontSize = 12
        $cb.Margin = New-Object System.Windows.Thickness(4, 4, 4, 4)
        $cb.Foreground = [System.Windows.Media.Brushes]::DarkSlateGray
        [void]$grid.Children.Add($cb)
        $script:SisaihChecks += $cb
    }

    $exeLeaf = if ($Info.ExePath) { Split-Path $Info.ExePath -Leaf } else { '-' }
    $txtLeaf = if ($Info.TxtPath) { Split-Path $Info.TxtPath -Leaf } else { 'não encontrado' }
    $script:SisaihDialog.FindName('TxtSisaihInfo').Text = "Arquivos para envio: $exeLeaf  |  $txtLeaf"
    $status = $script:SisaihDialog.FindName('TxtSisaihStatus')
    if ($Info.Update) {
        $status.Text = 'Atualização disponível'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(30, 142, 62))
    }
    else {
        $status.Text = 'Não existe versão recente'
        $status.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromRgb(212, 161, 0))
    }

    $script:SisaihDialog.FindName('BtnSisaihTodas').Add_Click({
        foreach ($c in $script:SisaihChecks) { $c.IsChecked = $true }
    })
    $script:SisaihDialog.FindName('BtnSisaihNenhuma').Add_Click({
        foreach ($c in $script:SisaihChecks) { $c.IsChecked = $false }
    })
    $script:SisaihDialog.FindName('BtnSisaihFechar').Add_Click({ $script:SisaihDialog.Close() })
    $script:SisaihDialog.FindName('CartaoSisaih').Add_MouseLeftButtonDown({
        try { $script:SisaihDialog.DragMove() } catch { }
    })
    $script:SisaihDialog.Add_KeyDown({
        param($sender, $e)
        if ($e.Key -eq [System.Windows.Input.Key]::Escape) { $sender.Close() }
    })
    # --- Envio manual ---
    $script:SisaihDialog.FindName('BtnSisaihManual').Add_Click({
        Invoke-LoggedAction -FunctionName 'SISAIH - Envio manual' -Action {
            $typed = Show-ComputerPrompt -Titulo 'Envio manual SISAIH' -OwnerWindow $script:SisaihDialog
            if ([string]::IsNullOrWhiteSpace($typed)) {
                Write-AppLog 'Envio manual SISAIH cancelado pelo usuário.' 'WARN'
                return
            }
            $id = ConvertTo-MachineId $typed
            if (-not $id) {
                [System.Windows.MessageBox]::Show("Identificação de máquina inválida: '$typed'. Informe um IPv4, fhsfa, fhsfasl ou fhsfaxxx (três números).", 'SISAIH', 'OK', 'Warning') | Out-Null
                Write-AppLog "Identificação de máquina inválida (envio manual SISAIH): $typed" 'ERROR'
                return
            }
            $script:SisaihDialog.IsEnabled = $false
            try { Send-SisaihFiles -Computers @($id) -OwnerWindow $script:SisaihDialog }
            finally { $script:SisaihDialog.IsEnabled = $true }
        }
    })
    # --- Envio das selecionadas ---
    $script:SisaihDialog.FindName('BtnSisaihEnvio').Add_Click({
        Invoke-LoggedAction -FunctionName 'SISAIH - Envio' -Action {
            $selected = @($script:SisaihChecks | Where-Object { $_.IsChecked } | ForEach-Object { [string]$_.Content })
            if ($selected.Count -eq 0) {
                [System.Windows.MessageBox]::Show('Selecione ao menos uma máquina.', 'SISAIH', 'OK', 'Warning') | Out-Null
                Write-AppLog 'Envio SISAIH sem máquinas selecionadas.' 'WARN'
                return
            }
            $script:SisaihDialog.IsEnabled = $false
            try { Send-SisaihFiles -Computers $selected -OwnerWindow $script:SisaihDialog }
            finally { $script:SisaihDialog.IsEnabled = $true }
        }
    })
    $script:SisaihDialog.Add_Closed({ $script:SisaihDialog = $null })
    Write-AppLog ("Janela Instalação SISAIH aberta. Status: {0}" -f $status.Text) 'OK'
    $null = $script:SisaihDialog.ShowDialog()
    Write-AppLog 'Janela Instalação SISAIH fechada.'
}
# ========================================================
# SISAIH - ENTRADA (botão): barra de progresso -> popup
# ========================================================
function Install-Sisaih {
    Invoke-LoggedAction -FunctionName 'SISAIH' -Action {
        $info = $null
        Show-ProgressWindow -Title 'SISAIH' -Subtitle 'Verificando versão no FTP do DATASUS...'
        try {
            $info = Get-SisaihUpdateInfo
            $script:SisaihExePath = $info.ExePath
            $script:SisaihTxtPath = $info.TxtPath
        }
        finally {
            if ($null -ne $script:ProgressWindow) {
                if ($script:ProgressBar.Value -ge 100) { Start-Sleep -Milliseconds 600 }
                Close-ProgressWindow
            }
        }
        Show-SisaihWindow -Info $info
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
# ========================================================
# BOTOES DOS PROGRAMAS A SEREM INSTALADOS
# ========================================================
# Primeira ferramenta: instalação/cópia Prodabel UCC.
$script:BtnFerramenta1.Add_Click({ Install-Prodabel -Nome 'UCC' })
# Segunda ferramenta: instalação/cópia Prodabel USL.
$script:BtnFerramenta2.Add_Click({ Install-Prodabel -Nome 'USL' })
# Terceira ferramenta: APAC (verifica FTP DATASUS e envia para as máquinas).
$script:BtnFerramenta3.Add_Click({ Install-Apac })
# Quarta ferramenta: BPA (mesmo fluxo do APAC, FTP DATASUS BPA).
$script:BtnFerramenta4.Add_Click({ Install-Bpa })
# Quinta ferramenta: SISAIH (mesmo fluxo, FTP DATASUS SIHD).
$script:BtnFerramenta5.Add_Click({ Install-Sisaih })

# ========================================================
# FINAL CODIGO.
$Window.Add_Closed({
    Write-AppLog 'Encerramento da janela principal.' 'OK'
})
Write-AppLog 'Interface carregada com sucesso.' 'OK'
$null = $Window.ShowDialog()
Write-AppLog 'Aplicativo encerrado.'
