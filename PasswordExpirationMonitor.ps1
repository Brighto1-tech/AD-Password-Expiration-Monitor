# Portfolio demonstration. No Active Directory or company systems are accessed.
# Run with Windows PowerShell 5.1: powershell.exe -NoProfile -STA -File .\PasswordExpirationMonitor.ps1
Add-Type -AssemblyName PresentationFramework

function Get-DemoUsers {
    $today = (Get-Date).Date
    @(
        [pscustomobject]@{ Employee='Alex Morgan'; Username='amorgan'; ExpirationDate=$today.AddDays(2) },
        [pscustomobject]@{ Employee='Taylor Reed'; Username='treed'; ExpirationDate=$today.AddDays(6) },
        [pscustomobject]@{ Employee='Jordan Lee'; Username='jlee'; ExpirationDate=$today.AddDays(12) }
    ) | ForEach-Object {
        $days = [int]($_.ExpirationDate - $today).TotalDays
        [pscustomobject]@{
            Employee=$_.Employee
            Username=$_.Username
            Expires=$_.ExpirationDate.ToString('MMM dd, yyyy')
            DaysLeft=$days
            Status=if ($days -le 3) {'CRITICAL'} elseif ($days -le 7) {'WARNING'} else {'UPCOMING'}
        }
    }
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="Password Expiration Monitor | Demo" Width="850" Height="530" MinWidth="650" MinHeight="380" WindowStartupLocation="CenterScreen" Background="#0F172A" FontFamily="Segoe UI">
<Window.Resources>
  <Style TargetType="Button"><Setter Property="Background" Value="#2563EB"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="16,9"/><Setter Property="Margin" Value="5"/></Style>
  <Style TargetType="DataGridColumnHeader"><Setter Property="Background" Value="#334155"/><Setter Property="Foreground" Value="White"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Padding" Value="9,0"/><Setter Property="BorderBrush" Value="#475569"/><Setter Property="BorderThickness" Value="0,0,1,1"/></Style>
  <Style TargetType="DataGridCell"><Setter Property="Foreground" Value="White"/><Setter Property="BorderThickness" Value="0"/></Style>
</Window.Resources>
<Grid Margin="24">
 <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
 <StackPanel Grid.Row="0" Margin="0,0,0,20"><TextBlock Text="PORTFOLIO DEMO" Foreground="#60A5FA" FontWeight="Bold" FontSize="14"/><TextBlock Text="Password Expiration Monitor" Foreground="White" FontWeight="Bold" FontSize="27"/><TextBlock Text="Fictional data | Next 14 days" Foreground="#94A3B8"/></StackPanel>
 <Border Grid.Row="1" Background="#1E293B" CornerRadius="12" Padding="18" Margin="0,0,0,18"><StackPanel Orientation="Horizontal"><StackPanel><TextBlock Text="PASSWORDS EXPIRING" Foreground="#94A3B8"/><TextBlock Name="TotalCount" Text="0" FontSize="30" FontWeight="Bold" Foreground="White"/></StackPanel><StackPanel Margin="75,0,0,0"><TextBlock Text="CRITICAL (0-3 DAYS)" Foreground="#F87171"/><TextBlock Name="CriticalCount" Text="0" FontSize="30" FontWeight="Bold" Foreground="#F87171"/></StackPanel></StackPanel></Border>
 <Border Grid.Row="2" Background="#1E293B" CornerRadius="12" Padding="12"><DataGrid Name="UserGrid" AutoGenerateColumns="False" IsReadOnly="True" CanUserAddRows="False" HeadersVisibility="Column" GridLinesVisibility="None" Background="#1E293B" Foreground="White" RowBackground="#1E293B" AlternatingRowBackground="#334155" BorderThickness="0" RowHeight="38" ColumnHeaderHeight="40"><DataGrid.Columns>
 <DataGridTextColumn Header="EMPLOYEE" Binding="{Binding Employee}" Width="*"/><DataGridTextColumn Header="USERNAME" Binding="{Binding Username}" Width="*"/><DataGridTextColumn Header="EXPIRES" Binding="{Binding Expires}" Width="*"/><DataGridTextColumn Header="DAYS LEFT" Binding="{Binding DaysLeft}" Width="90"/>
 <DataGridTemplateColumn Header="STATUS" Width="110"><DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Status}" FontWeight="Bold"><TextBlock.Style><Style TargetType="TextBlock"><Setter Property="Foreground" Value="#4ADE80"/><Style.Triggers><DataTrigger Binding="{Binding Status}" Value="CRITICAL"><Setter Property="Foreground" Value="#F87171"/></DataTrigger><DataTrigger Binding="{Binding Status}" Value="WARNING"><Setter Property="Foreground" Value="#FBBF24"/></DataTrigger></Style.Triggers></Style></TextBlock.Style></TextBlock></DataTemplate></DataGridTemplateColumn.CellTemplate></DataGridTemplateColumn>
 </DataGrid.Columns></DataGrid></Border>
 <StackPanel Grid.Row="3" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,16,0,0"><Button Name="RefreshButton" Content="Refresh demo"/><Button Name="ExportButton" Content="Export CSV"/><Button Name="CloseButton" Content="Close" Background="#475569"/></StackPanel>
</Grid>
</Window>
'@
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$grid = $window.FindName('UserGrid')
$total = $window.FindName('TotalCount')
$critical = $window.FindName('CriticalCount')
$script:users = @()
function Update-Dashboard {
    $script:users = @(Get-DemoUsers)
    $grid.ItemsSource = $null
    $grid.ItemsSource = $script:users
    $total.Text = [string]$script:users.Count
    $critical.Text = [string]@($script:users | Where-Object { $_.DaysLeft -le 3 }).Count
}
$window.FindName('RefreshButton').Add_Click({ Update-Dashboard })
$window.FindName('ExportButton').Add_Click({
    $dialog = New-Object Microsoft.Win32.SaveFileDialog
    $dialog.FileName = 'DemoPasswordExpirationReport.csv'
    $dialog.Filter = 'CSV files (*.csv)|*.csv'
    if ($dialog.ShowDialog() -eq $true) {
        $script:users | Export-Csv -Path $dialog.FileName -NoTypeInformation
        [System.Windows.MessageBox]::Show('Demo report exported.','Export complete') | Out-Null
    }
})
$window.FindName('CloseButton').Add_Click({ $window.Close() })
Update-Dashboard
$window.ShowDialog() | Out-Null
