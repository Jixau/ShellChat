  #todo 
  #load img as base64 with openfile dialog (for llava) and figure out how to add it into the API request.
  #Set up some kind of debate mode. Maybe add/reuse some combo boxes to select participants, and have a box for a topic, or use the send box and a special 'start debate' button that clears all the main text and sends instructions/topic and who is for/against.  Then we can take turns and just pass the history.
  #need to rework some of the naming and strings to be less NGE and more general
  #need to finish the debate function
     
    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Speech
    $synthesizer = New-Object System.Speech.Synthesis.SpeechSynthesizer 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="NERV MAGI Control Center" 
    $MyForm.Size = New-Object System.Drawing.Size(800,800) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(800,800)
    $MyForm.BackColor = [System.Drawing.Color]::MediumPurple
 
$IsDebateActive = $false
$DebateTurn = "For"  # Tracks who's turn it is, "For" or "Against"
$DebateTopic = ""
$ForParticipant = ""
$AgainstParticipant = ""

function Start-Debate {
    param(
        [string]$Topic,
        [string]$ForUser,
        [string]$AgainstUser
    )
    $global:IsDebateActive = $true
    $global:DebateTurn = "For"
    $global:DebateTopic = $Topic
    $global:ForParticipant = $ForUser
    $global:AgainstParticipant = $AgainstUser
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate started on topic: $Topic" -TextColor "Blue"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$ForUser is arguing FOR, $AgainstUser is arguing AGAINST" -TextColor "Blue"
}

function Send-DebateMessage {
    param(
        [string]$Message,
        [string]$Participant  # "For" or "Against"
    )
    if (-not $IsDebateActive) {
        [System.Windows.Forms.MessageBox]::Show("No active debate! Start a debate first.", "Debate Error")
        return
    }
    
    if ($DebateTurn -eq $Participant) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Participant>> $Message" -TextColor "DarkGreen"
        # Toggle turn
        $DebateTurn = if ($DebateTurn -eq "For") { "Against" } else { "For" }
    } else {
        [System.Windows.Forms.MessageBox]::Show("It's not $Participant's turn!", "Turn Error")
    }
}

function End-Debate {
    $global:IsDebateActive = $false
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate on topic '$DebateTopic' has ended!" -TextColor "Red"
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""
}
function present_color {
        # Get all named colors in System.Drawing.Color
        $namedColors = [System.Enum]::GetNames([System.Drawing.KnownColor])

        # Filter to keep only basic colors (excluding system colors)
        $basicNamedColors = $namedColors | Where-Object {
            [System.Drawing.Color]::FromName($_).IsSystemColor -eq $false
        }
        # Create an array of colors
        $colorArray = @($basicNamedColors)

        # Output the array to see the color names
        #$colorArray
}

Function Speak-Text {
    param([string]$Text)
    $synthesizer.SelectVoice("Microsoft Hazel Desktop")
    $synthesizer.SpeakAsync($Text)
}

function Get-ModelData {
    $url = 'http://localhost:11434/api/tags'
    $response = Invoke-RestMethod -Uri $url -Method Get
    return $response
}

function Convert-ModelDataToReadableFormat ($modelData) {
    $readableData = @()
    foreach ($model in $modelData.models) {
        $details = $model.details
        $modelInfo = @"
Model Name: $($model.name)
Modified At: $($model.modified_at)
Size: $($model.size)
Digest: $($model.digest)
Family: $($details.family)
Format: $($details.format)
Parameter Size: $($details.parameter_size)
Quantization Level: $($details.quantization_level)
"@
        $readableData += $modelInfo
    }
    return $readableData -join "`n"
}

function Update-RichTextBox {
    $modelData = Get-ModelData
    $readableText = Convert-ModelDataToReadableFormat -modelData $modelData
    $mtxtMain.Text = $readableText
}

function Get-ModelNamesFromData ($modelData) {
    $modelNames = $modelData.models | ForEach-Object { $_.name }
    return $modelNames
}

function Populate-ListBoxWithModels {
    $modelData = Get-ModelData
    $modelNames = Get-ModelNamesFromData -modelData $modelData
    $mlstModels.Items.Clear()
    foreach ($modelName in $modelNames) {
        $mlstModels.Items.Add($modelName)
    }
    Populate-ComboBoxes
}

function Get-ModelDetailsByName ($modelName) {
    $url = 'http://localhost:11434/api/show'
    $body = @{
        "name" = $modelName
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri $url -Method Post -Body $body -ContentType 'application/json'
    return $response
}

function Update-RichTextBoxWithModelDetails {
    $selectedModelName = $mlstmodels.SelectedItem.ToString()
    $modelDetails = Get-ModelDetailsByName -modelName $selectedModelName
    $formattedDetails = Format-ReadableModelDetails -modelDetails $modelDetails
    $mtxtMain.Text = $formattedDetails
}

function Format-ReadableModelDetails ($modelDetails) {
    # Converting model details to JSON and then to a readable format
    $formattedText = ConvertTo-Json $modelDetails -Depth 10

    # Replace escaped newline characters with actual newlines for better readability
    $formattedText = $formattedText -replace '\\n', "`n" -replace '\\u0027', "'"

    return $formattedText
}

Function Check_Services {
        # 0=Nothing, 4=Both 2/3=Either Only
        $ServicesUp = 0
        $process = Get-Process | Where-Object {$_.ProcessName -eq "vmmemWSL"}
        $wslRunning = Get-Process | Where-Object { $_.ProcessName -like "*wslrelay*" -or $_.ProcessName -like "*wslho*" }

        if (Test-OllamaIsRunning){$lblOllama.backcolor = "lime"}else{$lblOllama.backcolor = "red"}
        if ($wslRunning){$lblWSL.backcolor = "lime"}else{$lblWSL.backcolor = "red"}
        
        # Call the function to populate
        #Populate-ComboBoxes

}

Function AppendColoredText {
    param(
        [Parameter(Mandatory=$true)]
        [System.Windows.Forms.RichTextBox]$RichTextBox,

        [Parameter(Mandatory=$true)]
        [string]$TextToAppend,

        [Parameter(Mandatory=$true)]
        [string]$TextColor
    )

    # Convert the string color name to a System.Drawing.Color object
    $color = [System.Drawing.Color]::FromName($TextColor)
    $defaultColor = [System.Drawing.Color]::Black  # Default color after appending
    $texttoappend += "`r`n"

    # Append new line with color
    $RichTextBox.SuspendLayout()
    try {
        $currentLength = $RichTextBox.TextLength
        $RichTextBox.AppendText($TextToAppend)
        $RichTextBox.Select($currentLength, $TextToAppend.Length)
        $RichTextBox.SelectionColor = $color
        # Reset color to default after appending
        $RichTextBox.Select($RichTextBox.TextLength, 0)
        $RichTextBox.SelectionColor = $defaultColor
        }
    finally {
        $RichTextBox.ResumeLayout()
    }

    # Scroll to the bottom and reset selection
    $RichTextBox.Select($RichTextBox.TextLength, 0)
    $RichTextBox.ScrollToCaret()
}

Function Send-Message {
    Param(
        [string]$Prompt,
        [string]$URI,
        [string[]]$SelectedModels = @(),  # For sending to selected or single
        [string]$MessageType = "direct",  # Options: "direct", "magi", "seele"
        [string]$MetaRole = ""  # Used only for MAGI messages
    )

    $totalModels = $SelectedModels.Count
    $progressBar.Maximum = $totalModels
    $progressBar.Value = 0

    $Seele_Time_Start = Get-Date

    $header = ""
    $meta = ""
    $start = Get-Date

    # Handle Meta Information for MAGI types
    if ($MessageType -eq "magi") {
        switch ($MetaRole) {
            "MAGI1" { $meta = "You are a philosopher, Your role is to look at the philisophical and ethical side of the chat so far. Please reply as '[Melchior-MAGI 1]>>'" }
            "MAGI2" { $meta = "You are a scientist, Your role is to look at the scientific and innovative side of the chat so far. Please reply as '[Balthasar-MAGI 2]>>'" }
            "MAGI3" { $meta = "You are an engineer, Your role is to look at the engineering and feasability side of the chat so far. Please reply as '[Casper-MAGI 3]>>'" }
          "ARBITER" { $meta = "You are an Arbiter, Your role is to break ties, and judge the logic, accuracy and relivance of the previous chat so far. Please reply as 'ARBITER>>'" }
        }
    }

        # Adjust how historical chat is included
    if ($MessageType -ne "seele") {
        $conversationText = "<#Historical Conversation: $($mtxtMain.text)#><#You are known as: $($mlstModels.SelectedItem.split(":")[0])#>"
    }else{
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt`r`n"-TextColor "MediumPurple" #Only put the prompt once at the top of the chat.
    }

    # Select models based on message type
    $modelsToSend = @()
    if ($MessageType -eq "seele") {
        $modelsToSend = $SelectedModels
    } else {
        $modelsToSend += $mlstModels.SelectedItem
    }

    foreach ($model in $modelsToSend) {
        $start = Get-Date
        $header = "[$model] "
        $body = @{
            model = $model
            prompt = "<#Meta: $meta#>$conversationText<#Prompt:$Prompt#>"
            stream = $false
        } | ConvertTo-Json

        
            $progressBar.PerformStep()
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "User>>$($model.split(":")[0])" -TextColor "MediumOrchid"
            if ($MessageType -ne "seele") {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt`r`n"-TextColor "Orchid"
            }
            $MyForm.Refresh()
        Try {
            $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
            $result = $response.Content | ConvertFrom-Json
            $end = Get-Date
            $totaltime = ($end - $start).ToString("hh\:mm\:ss")
            $MyForm.Refresh()
            if ($result.response) {
                $systemmessage = "$($model.split(":")[0])>>"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Chartreuse"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $result.response -TextColor "MediumSeaGreen"
                if($SpeechCheck.CheckState -ieq "Checked"){speak-text $result.response}
                if($SystemMessageCheck.CheckState -ine "Checked"){
                $systemmessage = "[SYSTEM] <$model> - Response Time: $totaltime`r`n"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Yellow"
                }
            } else {
                $mtxtMain.Text += "[SYSTEM]Error: No response data!`r`n"
            }
        } Catch {
            $systemmessage = "[SYSTEM]Error: $_`r`n`r`n"
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Red"
        }
        $mtxtMain.Select($mtxtMain.Text.Length, 0)
        $mtxtMain.ScrollToCaret()
        $MyForm.Refresh()
        Start-Sleep -Milliseconds 500  # Consider whether this sleep is still needed
    }
        $Seele_Time_End = Get-Date
        $Seele_Total_Time = ($Seele_Time_End - $Seele_Time_Start).ToString("hh\:mm\:ss")
        
        if($MessageType -eq "Seele"){
            $systemmessage = "[SYSTEM]Total Response Time: $Seele_Total_Time`r`n"
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Yellow"
        }
    
        $progressBar.Value = 0  # Reset progress bar after completion
    

}

Function Populate-ComboBoxes {
    foreach ($comboBox in $comboBoxes) {
        $comboBox.Items.Clear()
        foreach ($model in $mlstModels.Items) {
            $comboBox.Items.Add($model)
        }
        # Set to a random model initially
        $randomIndex = Get-Random -Minimum 0 -Maximum $comboBox.Items.Count
        $comboBox.SelectedIndex = $randomIndex
    }
}

function Test-OllamaIsRunning {
    $url = 'http://localhost:11434/'
    try {
        # Sending the GET request
        $response = Invoke-RestMethod -Uri $url -Method Get
        # Check if the response contains the specific text
        $isRunning = $response -match 'Ollama is running'
    } catch {
        # If there's any error (like server not responding), assume not running
        Write-Host "Failed to connect to the server: $_"
        $isRunning = $false
    }
    return $isRunning
}

function Stop-Speech {
    $synthesizer.SpeakAsyncCancelAll()
}

function Pause-Speech {
    $synthesizer.Pause()
}

function Resume-Speech {
    $synthesizer.Resume()
}

function Start_Debate{
        $mtxtMain.Text = ""  # Clear existing text
        $debateTopic = $mtxtTopic.Text
        $forParticipant = $comboBoxFor.SelectedItem
        $againstParticipant = $comboBoxAgainst.SelectedItem
        $initialMessage = "Debate Topic: $debateTopic`nFor: $forParticipant`nAgainst: $againstParticipant"
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend $initialMessage -TextColor "Gold"
        $IsDebateActive = $true
        $DebateTurn = "For"  # Start with the "For" side
}

        $mtxtMain = New-Object System.Windows.Forms.RichTextBox 
                $mtxtMain.Text="" 
                $mtxtMain.Top="30" 
                $mtxtMain.Left="185" 
                $mtxtMain.Anchor="Left,Top,right,bottom" 
                $mtxtMain.MultiLine="$True" 
                $mtxtMain.ScrollBars = 'Vertical'
        $mtxtMain.Size = New-Object System.Drawing.Size(580,395)
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", 15, [System.Drawing.FontStyle]::Bold)
        $mtxtMain.Font = $font 
        $mtxtMain.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
        $MyForm.Controls.Add($mtxtMain) 
         
 
        $mtxtSend = New-Object System.Windows.Forms.RichTextBox 
                $mtxtSend.Text="Click Here to Type your Message!" 
                $mtxtSend.Top="430" 
                $mtxtSend.Left="10" 
                $mtxtSend.Anchor="Left,bottom,right" 
                $mtxtSend.MultiLine="$False" 
                $mtxtSend.ScrollBars = 'Vertical'
                $mtxtSend.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
                $mtxtSend.ForeColor = [System.Drawing.Color]::"DarkCyan"
                $mtxtSend.Font = $font 
        $mtxtSend.Size = New-Object System.Drawing.Size(755,215) 

        # Event to clear the placeholder when the text box gets focus
        $mtxtSend.Add_GotFocus({
            if ($mtxtSend.Text -eq 'Click Here to Type your Message!') {
                $mtxtSend.Text = ''
            }
        })
        # Event to restore the placeholder when the text box loses focus
        $mtxtSend.Add_LostFocus({
            if ($mtxtSend.Text -eq '') {
                $mtxtSend.Text = 'Click Here to Type your Message!'
            }
        })

        $MyForm.Controls.Add($mtxtSend) 
 
        $mtxtURI = New-Object System.Windows.Forms.TextBox 
                $mtxtURI.Text="http://localhost:11434/api/generate" 
                $mtxtURI.Top="655" 
                $mtxtURI.Left="444" 
                $mtxtURI.Anchor="bottom,left" 
                #$mtxtURI.MultiLine="$False" 
        $mtxtURI.Size = New-Object System.Drawing.Size(100,23) 
        $MyForm.Controls.Add($mtxtURI) 
 
        $mbtnSend = New-Object System.Windows.Forms.Button 
                $mbtnSend.Text="Send" 
                $mbtnSend.Top="655" 
                $mbtnSend.Left="47" 
                $mbtnSend.Anchor="Left,bottom" 
        $mbtnSend.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSend.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.text -MessageType "direct";$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSend) 

        $mbtnSendM1 = New-Object System.Windows.Forms.Button 
                $mbtnSendM1.Text="MAGI 1" 
                $mbtnSendM1.Top="685" 
                $mbtnSendM1.Left="47" 
                $mbtnSendM1.Anchor="Left,bottom" 
        $mbtnSendM1.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM1.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI1" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM1) 

        $mbtnSendM2 = New-Object System.Windows.Forms.Button 
                $mbtnSendM2.Text="MAGI 2" 
                $mbtnSendM2.Top="685" 
                $mbtnSendM2.Left="147" 
                $mbtnSendM2.Anchor="Left,bottom" 
        $mbtnSendM2.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM2.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI2" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM2) 

        $mbtnSendM3 = New-Object System.Windows.Forms.Button 
                $mbtnSendM3.Text="MAGI 3" 
                $mbtnSendM3.Top="685" 
                $mbtnSendM3.Left="247" 
                $mbtnSendM3.Anchor="Left,bottom" 
        $mbtnSendM3.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM3.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI3" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM3) 

        $mbtnSendOL = New-Object System.Windows.Forms.Button 
                $mbtnSendOL.Text="ARBITER" 
                $mbtnSendOL.Top="685" 
                $mbtnSendOL.Left="347" 
                $mbtnSendOL.Anchor="Left,bottom" 
        $mbtnSendOL.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendOL.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "ARBITER" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendOL) 

        $mbtnSendSeele = New-Object System.Windows.Forms.Button 
                $mbtnSendSeele.Text="SEELE" 
                $mbtnSendSeele.Top="685" 
                $mbtnSendSeele.Left="447" 
                $mbtnSendSeele.Anchor="Left,bottom" 
        $mbtnSendSeele.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendSeele.Add_Click({$selectedModels = $mlstModels.selecteditems;Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "seele" -SelectedModels $selectedModels;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendSeele) 

        $mbtnStopvoice = New-Object System.Windows.Forms.Button 
                $mbtnStopvoice.Text="⏹" 
                $mbtnStopvoice.Top="1" 
                $mbtnStopvoice.Left="655" 
                $mbtnStopvoice.Anchor="Right,Top" 
                $mbtnstopvoice.font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
        $mbtnStopvoice.Size = New-Object System.Drawing.Size(30,30)
        $mbtnStopvoice.Add_Click({Stop-Speech})
        $MyForm.Controls.Add($mbtnStopvoice) 

        $btnTogglePause = New-Object System.Windows.Forms.Button
                $btnTogglePause.Text = "⏸"
                $btnTogglePause.top="1"
                $btnTogglePause.left="625"
                $btnTogglePause.anchor="right,top"
                $btnTogglePause.Size = New-Object System.Drawing.Size(30,30)
                $btnTogglePause.Font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
                $btnTogglePause.Add_Click({
                if ($btnTogglePause.Text -eq '⏸') {
                    $synthesizer.Pause()
                    $btnTogglePause.Text = '▶'
                } elseif ($btnTogglePause.Text -eq '▶') {
                    $synthesizer.Resume()
                    $btnTogglePause.Text = '⏸'
                }
            })
        $myForm.controls.add($btnTogglePause)


        $mbtnClear = New-Object System.Windows.Forms.Button 
                $mbtnClear.Text="Clear" 
                $mbtnClear.Top="655" 
                $mbtnClear.Left="150" 
                $mbtnClear.Anchor="Left,bottom" 
        $mbtnClear.Size = New-Object System.Drawing.Size(100,23)
        $mbtnClear.Add_Click({$mtxtMain.text = ""}) 
        $MyForm.Controls.Add($mbtnClear) 

        $mbtnKill = New-Object System.Windows.Forms.Button 
                $mbtnKill.Text="KILL WSL" 
                $mbtnKill.Top="655" 
                $mbtnKill.Left="250" 
                $mbtnKill.Anchor="Left,bottom" 
        $mbtnKill.Size = New-Object System.Drawing.Size(100,23)
        $mbtnKill.Add_Click({& WSL --shutdown;Check_Services}) 
        $MyForm.Controls.Add($mbtnKill) 

        $lblWSL = New-Object system.windows.forms.label
              $lblWSL.Text="WSL" 
                $lblWSL.Top="660" 
                $lblWSL.Left="360" 
                $lblWSL.Anchor="Left,bottom" 
                $lblWSL.backcolor = "red"
        $lblWSL.Size = New-Object System.Drawing.Size(30,15)
        $MyForm.Controls.Add($lblWSL)   

        $lblOllama = New-Object system.windows.forms.label
              $lblOllama.Text="Ollama" 
                $lblOllama.Top="660" 
                $lblOllama.Left="395" 
                $lblOllama.Anchor="Left,bottom" 
                $lblOllama.backcolor = "red"
                $lblOllama.Add_MouseDoubleClick({& wsl;sleep 500; check_services})
        $lblOllama.Size = New-Object System.Drawing.Size(40,15)
        $MyForm.Controls.Add($lblOllama)   
        
        $mlstModels = New-Object System.Windows.Forms.ListBox
                $mlstModels.Top="30"
                $mlstModels.Left="10"
                $mlstModels.Height="405"
                $mlstModels.Width="170"
                $mlstModels.SelectionMode = "MultiExtended"
                $mlstModels.Anchor="Left,bottom,top" 
                $mlstModels.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
                $mlstModels.ForeColor = [System.Drawing.Color]::Chartreuse
                $font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
                $mlstModels.Font = $font 
                $mlstModels.Add_MouseDoubleClick({
                # Check if an item is actually selected when double-clicked
                if ($mlstModels.SelectedIndex -ne -1) {
                    Update-RichTextBoxWithModelDetails
                }
})
  
        $MyForm.Controls.Add($mlstModels)

        # Create combo boxes for each MAGI and ARBITER role
        $comboBoxMagi1 = New-Object System.Windows.Forms.ComboBox
        $comboBoxMagi2 = New-Object System.Windows.Forms.ComboBox
        $comboBoxMagi3 = New-Object System.Windows.Forms.ComboBox
        $comboBoxArbiter = New-Object System.Windows.Forms.ComboBox
        $comboBoxFor = New-Object System.Windows.Forms.ComboBox
        $comboBoxAgainst = New-Object System.Windows.Forms.ComboBox

        # An array of combo boxes for easier setup
        $comboBoxes = @($comboBoxMagi1, $comboBoxMagi2, $comboBoxMagi3, $comboBoxArbiter, $comboBoxFor, $comboBoxAgainst)

        # Common properties
        foreach ($comboBox in $comboBoxes) {
            $comboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
            $comboBox.Width = 100
            $comboBox.Height = 21
            $comboBox.Anchor = "Left,Bottom"
        }

        # Positioning the combo boxes
        $comboBoxMagi1.Location = New-Object System.Drawing.Point(49, 710) # Adjust coordinates as needed
        $comboBoxMagi2.Location = New-Object System.Drawing.Point(150, 710) # Adjust coordinates as needed
        $comboBoxMagi3.Location = New-Object System.Drawing.Point(250, 710) # Adjust coordinates as needed
        $comboBoxArbiter.Location = New-Object System.Drawing.Point(350, 710) # Adjust coordinates as needed
        $comboBoxFor.Location = New-Object System.Drawing.Point(555, 685)
        $comboBoxAgainst.Location = New-Object System.Drawing.Point(555, 715)

        # Add combo boxes to form
        $MyForm.Controls.AddRange($comboBoxes)
        

        # TextBox for entering the debate topic
        $mtxtTopic = New-Object System.Windows.Forms.TextBox
        $mtxtTopic.Text = "Enter debate topic here"
        $mtxtTopic.Top = 655
        $mtxtTopic.Left = 555
        $mtxtTopic.Width = 200
        $mtxtTopic.Anchor = "Right, Left,bottom"

        # Button to start the debate
        $mbtnStartDebate = New-Object System.Windows.Forms.Button
        $mbtnStartDebate.Text = "Start Debate"
        $mbtnStartDebate.Top = 683
        $mbtnStartDebate.Left = 660
        $mbtnStartDebate.Width = 85
        $mbtnStartDebate.anchor = "Bottom,left"
        $mbtnStartDebate.Add_Click({Start_Debate})


        $myForm.Controls.Add($mtxtTopic)
        $myForm.Controls.Add($mbtnStartDebate)

        $SpeechCheck = New-Object System.Windows.Forms.Checkbox
            $Speechcheck.Location = New-object System.Drawing.Point(700, 5)
            $speechcheck.Text = "Speech"
            $speechcheck.size = New-Object System.Drawing.Size(75,20)
            $speechcheck.Anchor="right,top"
            $speechcheck.Checked = $False
        $myform.Controls.Add($speechcheck)

        $SystemMessageCheck = New-Object System.Windows.Forms.Checkbox
            $SystemMessageCheck.Location = New-object System.Drawing.Point(670,710)
            $SystemMessageCheck.Text = "Suppress System"
            $SystemMessageCheck.size = New-Object System.Drawing.Size(120,25)
            $SystemMessageCheck.Anchor="right,bottom"
            $SystemMessageCheck.Checked = $True
        $myform.Controls.Add($SystemMessageCheck)



        # Creating a progress bar
        $progressBar = New-Object System.Windows.Forms.ProgressBar
            $progressBar.Location = New-Object System.Drawing.Point(0, 740) 
            $progressBar.Size = New-Object System.Drawing.Size(790, 20) 
            $progressBar.Minimum = 0
            $progressBar.Maximum = 100 
            $progressBar.Step = 1
            $progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
            $progressBar.Anchor="Left,bottom,right"
        $MyForm.Controls.Add($progressBar)

        foreach ($color in $colorArray){
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend $color -TextColor $color
           #write-host $color
        }

        present_color
        #New Model Information Gathering:
        Check_Services
        #Update-RichTextBox
        Populate-ListBoxWithModels
    

        $MyForm.ShowDialog()