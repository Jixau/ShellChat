 
     
    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="NERV MAGI Control Center" 
    $MyForm.Size = New-Object System.Drawing.Size(800,800) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(800,800)
 


Function Check_Services {
        # 0=Nothing, 4=Both 2/3=Either Only
        $ServicesUp = 0
        $process = Get-Process | Where-Object {$_.ProcessName -eq "vmmemWSL"}
        $wslRunning = Get-Process | Where-Object { $_.ProcessName -like "*wslrelay*" -or $_.ProcessName -like "*wslho*" }

        if ($process){$lblOllama.backcolor = "lime"}else{$lblOllama.backcolor = "red"}
        if ($wslRunning){$lblWSL.backcolor = "lime"}else{$lblWSL.backcolor = "red"}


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

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "User>>$($model.split(":")[0])" -TextColor "Magenta"
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt`r`n"-TextColor "Purple"
            $MyForm.Refresh()
        Try {
            $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
            $result = $response.Content | ConvertFrom-Json
            $end = Get-Date
            $totaltime = ($end - $start).ToString("hh\:mm\:ss")
            $MyForm.Refresh()
            if ($result.response) {
                $systemmessage = "$($model.split(":")[0])>>"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Blue"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $result.response -TextColor "DarkBlue"

                $systemmessage = "[SYSTEM] <$model> - Response Time: $totaltime`r`n"
                AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Red"
                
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
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend $systemmessage -TextColor "Red"
        }
}


        $mtxtMain = New-Object System.Windows.Forms.RichTextBox 
                $mtxtMain.Text="" 
                $mtxtMain.Top="30" 
                $mtxtMain.Left="185" 
                $mtxtMain.Anchor="Left,Top,right,bottom" 
                $mtxtMain.MultiLine="$True" 
        $mtxtMain.Size = New-Object System.Drawing.Size(580,395)
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", 10, [System.Drawing.FontStyle]::Bold)
        $mtxtMain.Font = $font 
        $MyForm.Controls.Add($mtxtMain) 
         
 
        $mtxtSend = New-Object System.Windows.Forms.TextBox 
                $mtxtSend.Text="Click Here to Type your Message!" 
                $mtxtSend.Top="430" 
                $mtxtSend.Left="10" 
                $mtxtSend.Anchor="Left,bottom,right" 
                $mtxtSend.MultiLine="$True" 
                $mtxtMain.ScrollBars = 'Vertical'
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
                $mtxtURI.Anchor="right,bottom,left" 
                $mtxtURI.MultiLine="$True" 
        $mtxtURI.Size = New-Object System.Drawing.Size(300,23) 
        $MyForm.Controls.Add($mtxtURI) 
 
        $mbtnSend = New-Object System.Windows.Forms.Button 
                $mbtnSend.Text="Send" 
                $mbtnSend.Top="655" 
                $mbtnSend.Left="47" 
                $mbtnSend.Anchor="Left,bottom" 
        $mbtnSend.Size = New-Object System.Drawing.Size(100,23)
        #$mbtnSend.Add_Click({Send_Message;$mtxtSend.text = ""}) 
        $mbtnSend.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.text -MessageType "direct";$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSend) 

        $mbtnSendM1 = New-Object System.Windows.Forms.Button 
                $mbtnSendM1.Text="MAGI 1" 
                $mbtnSendM1.Top="685" 
                $mbtnSendM1.Left="47" 
                $mbtnSendM1.Anchor="Left,bottom" 
        $mbtnSendM1.Size = New-Object System.Drawing.Size(100,23)
        #$mbtnSendM1.Add_Click({Send_Message_Magi -model MAGI1 -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""})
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
                $lblWSL.Left="350" 
                $lblWSL.Anchor="Left,bottom" 
                $lblWSL.backcolor = "red"
        $lblWSL.Size = New-Object System.Drawing.Size(30,15)
        $MyForm.Controls.Add($lblWSL)   

        $lblOllama = New-Object system.windows.forms.label
              $lblOllama.Text="Ollama" 
                $lblOllama.Top="660" 
                $lblOllama.Left="385" 
                $lblOllama.Anchor="Left,bottom" 
                $lblOllama.backcolor = "red"
        $lblOllama.Size = New-Object System.Drawing.Size(40,15)
        $MyForm.Controls.Add($lblOllama)   
        
        $mlstModels = New-Object System.Windows.Forms.ListBox
                $mlstModels.Top="30"
                $mlstModels.Left="10"
                $mlstModels.Height="405"
                $mlstModels.Width="170"
                $mlstModels.SelectionMode = "MultiExtended"
                $mlstModels.Anchor="Left,bottom,top" 
        $MyForm.Controls.Add($mlstModels)

        # Creating a progress bar
        $progressBar = New-Object System.Windows.Forms.ProgressBar
        $progressBar.Location = New-Object System.Drawing.Point(10, 745)  # Adjust as needed
        $progressBar.Size = New-Object System.Drawing.Size(770, 20)  # Adjust width as needed
        $progressBar.Minimum = 0
        $progressBar.Maximum = 100  # You can adjust this based on the number of models
        $progressBar.Step = 1
        $progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous

        $MyForm.Controls.Add($progressBar)



# Get the list of llamas from WSL ollama
$llamas = wsl ollama list

# Split the output into lines if it's not already an array
$llamas = $llamas -split "`n"

# Use a proper for loop to iterate over each element in the array
        for ($i = 1; $i -lt $llamas.Length; $i++) {
            # Split the current line on whitespace and get the first part
            $firstPart = $llamas[$i].Split()[0]
            Write-Output $firstPart
            $mlstModels.items.add($firstpart)

}

        $mlstModels.SelectedIndex = 0
        Check_Services
        $MyForm.ShowDialog()
