 
     
    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="LLM AI Conflict Resolution and Creation tool for people, by people (mostly)." 
    $MyForm.Size = New-Object System.Drawing.Size(800,800) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(800,800)
 


Function Send_Message {
    # Retrieve the selected model name and the prompt text from the form controls
    $modelName = $mlstModels.SelectedItem
    $prompt = $mtxtSend.Text
    $localURI = $mtxtURI.Text
    
    # Create a header with the selected model name
    $header = "[$modelName] "

    # Append the header and user's message to the main chat box
    #$mtxtMain.text += "User>> " + $header + $prompt + "`r`n`r`n"
    $mtxtMain.text += "User>> " + $prompt + "`r`n`r`n"


    # Prepare the body with the header and the new prompt
    $body = @{
        model = $modelName  # Here, you might actually send just the model identifier expected by the API, if necessary
        prompt = $header + $prompt
        stream = $false
    } | ConvertTo-Json

    try {
        # Send the POST request with the body to the API endpoint
        $starttime = Get-Date
        $response = Invoke-WebRequest -Method POST -Body $body -Uri $localURI -ContentType "application/json"
        $result = $response.Content | ConvertFrom-Json
        $endtime = Get-Date
        $totaltime = ($endtime - $starttime).ToString("hh\:mm\:ss")

        # Check if a response was received and update the chat box accordingly
        if ($result.response) {
            $mtxtMain.Text += "$modelName>> `r`n" + $result.response + "`r`n`r`n$model - Response Time: $totaltime`r`n`r`n"
            
        } else {
            $mtxtMain.Text += "Error: Received response but couldn't find expected data.`r`n`r`n"
        }
    } catch {
        $mtxtMain.Text += "Error: $_`r`n`r`n"
    }

    # Clear the input textbox for the next message
    $mtxtMain.Select($mtxtMain.Text.Length, 0)
    $mtxtMain.ScrollToCaret()
}

Function Send_Message_Magi {
    param(
        [string]$Model,
        [string]$Prompt,
        [string]$URI
    )

    switch ($Model) {
        "MAGI1" {
            $Meta = "You are a philosopher, primarily focused on the ethical and philosophical dimensions of questions. You will be asked your opinion on an on-going chat, please fulfil the request as best you can and Please reply as '[Melchior-Magi 1]>>'"
        }
        "MAGI2" {
            $Meta = "You are a scientist, tasked with providing scientifically accurate information and analysis. You will be asked your opinion on an on-going chat, please fulfil the request as best you can and Please reply as '[Balthasar-Magi 2]>>'"
        }
        "MAGI3" {
            $Meta = "You are an engineer, responsible for offering practical, technically feasible solutions. You will be asked your opinion on an on-going chat, please fulfil the request as best you can and Please reply as '[Casper-Magi 3]>>'"
        }
        "ARBITOR" {
            $Meta = "You are an Arbitor, You have been called in to evaluate the previous discussion and give your opinion on anyone and everyone. If any of the LLMs especially, the ones listed as MAGI's responses seem inaccurate or wrong, please let me know with an (OOC) message Please reply as 'ARBITOR>>'"
        }
    }  # Closing brace for switch

    try {
        $body = @{
            model = $mlstModels.SelectedItem
            prompt = "<#Meta: $Meta#><#Historical Conversation $($mtxtMain.text)#> <#Prompt:#> $Prompt"
            stream = $false
        } | ConvertTo-Json
        
        $timestart = Get-Date
        $mtxtMain.text += "User To MAGI>> " + $prompt + "`r`n`r`n"
        #This next line takes forever to spin up each model and locks the form up
        $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
        $result = $response.Content | ConvertFrom-Json

        $timeend = Get-Date
        $totaltime = ($timeend - $timestart).ToString("hh\:mm\:ss")

        # Check if a response was received and update the chat box accordingly
        if ($result.response) {
            $mtxtMain.Text += "`r`n`r`n[$model]:>>`r`n" + $result.response + "`r`n`r`n$model - Response Time: $totaltime`r`n`r`n"
        } else {
            $mtxtMain.Text += "Error: Received response but couldn't find expected data.`r`n`r`nTotal Response Time: $totaltime`r`n`r`n"
        }
    } catch {
        $mtxtMain.Text += "Error: $_`r`n`r`n"
    }

    # Clear the input textbox for the next message
    $mtxtMain.Select($mtxtMain.Text.Length, 0)
    $mtxtMain.ScrollToCaret()
}

Function Send_Message_Seele {
    param(
        [string]$Prompt,
        [string]$URI
    )
 
    $Seele_Start = Get-date
    $times = @()
    
    # Get selected LLMs from the ListBox
    $selectedModels = $mlstModels.SelectedItems

    foreach ($model in $selectedModels) {
        # Update UI if necessary, e.g., indicate which model is currently being queried
        # Maybe change the listbox item's color or update a status label?
        
        # Create a header with the selected model name
        $header = "[$model] "

        # Append the user's message to the main chat box without the model's name
        $mtxtMain.text += "User>> " + $Prompt + "`r`n`r`n"

        # Prepare the body with the model and the new prompt
        $body = @{
            model = $model
            prompt = $Prompt
            stream = $false
        } | ConvertTo-Json

        try {
            # Send the POST request with the body to the API endpoint
            $timestart = Get-Date
            $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
            $result = $response.Content | ConvertFrom-Json
            
            $timeend = get-date
            $totaltime = ($timeend - $timestart).ToString("hh\:mm\:ss")

            # Check if a response was received and update the chat box accordingly
            if ($result.response) {
                $mtxtMain.Text += "$model>> `r`n" + $result.response + "`r`n`r`n$model - Response Time: $totaltime`r`n"
                $times += "$totalTime`r`n"
            } else {
                $mtxtMain.Text += "Error: Received response but couldn't find expected data.`r`n`r`n"
            }
        } catch {
            $mtxtMain.Text += "Error: $_`r`n`r`n"
        }

        # Scroll the main chat box to the latest message
        $mtxtMain.Select($mtxtMain.Text.Length, 0)
        $mtxtMain.ScrollToCaret()

        # Refresh the form to update the UI immediately
        $MyForm.Refresh()

        # Add a small delay between requests to not overwhelm the server
        Start-Sleep -Milliseconds 500
    }
    $Seele_End = Get-Date
    $Seele_Total = ($Seele_end-$Seele_Start).ToString("hh\:mm\:ss")
    $mtxtMain.text += "`r`n`r`nTotal Time for All:$Seele_Total`r`nIndividual Times:`r`n $times"
    $mtxtMain.Select($mtxtMain.Text.Length, 0)
    $mtxtMain.ScrollToCaret()
}

Function Check_Services {
        # 0=Nothing, 4=Both 2/3=Either Only
        $ServicesUp = 0
        $process = Get-Process | Where-Object {$_.ProcessName -eq "vmmemWSL"}
        $wslRunning = Get-Process | Where-Object { $_.ProcessName -like "*wslrelay*" -or $_.ProcessName -like "*wslho*" }

        if ($process){$lblOllama.backcolor = "lime"}else{$lblOllama.backcolor = "red"}
        if ($wslRunning){$lblWSL.backcolor = "lime"}else{$lblWSL.backcolor = "red"}


}



        $mtxtMain = New-Object System.Windows.Forms.RichTextBox 
                $mtxtMain.Text="" 
                $mtxtMain.Top="30" 
                $mtxtMain.Left="185" 
                $mtxtMain.Anchor="Left,Top,right,bottom" 
                $mtxtMain.MultiLine="$True" 
        $mtxtMain.Size = New-Object System.Drawing.Size(580,400)
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", 10, [System.Drawing.FontStyle]::Bold)
        $mtxtMain.Font = $font 
        $MyForm.Controls.Add($mtxtMain) 
         
 
        $mtxtSend = New-Object System.Windows.Forms.TextBox 
                $mtxtSend.Text="Click Here to Type your Message!" 
                $mtxtSend.Top="446" 
                $mtxtSend.Left="45" 
                $mtxtSend.Anchor="Left,bottom,right" 
                $mtxtSend.MultiLine="$True" 
                $mtxtMain.ScrollBars = 'Vertical'
        $mtxtSend.Size = New-Object System.Drawing.Size(700,200) 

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
        $mbtnSend.Add_Click({Send_Message;$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSend) 

        $mbtnSendM1 = New-Object System.Windows.Forms.Button 
                $mbtnSendM1.Text="MAGI 1" 
                $mbtnSendM1.Top="685" 
                $mbtnSendM1.Left="47" 
                $mbtnSendM1.Anchor="Left,bottom" 
        $mbtnSendM1.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM1.Add_Click({Send_Message_Magi -model MAGI1 -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSendM1) 

        $mbtnSendM2 = New-Object System.Windows.Forms.Button 
                $mbtnSendM2.Text="MAGI 2" 
                $mbtnSendM2.Top="685" 
                $mbtnSendM2.Left="147" 
                $mbtnSendM2.Anchor="Left,bottom" 
        $mbtnSendM2.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM2.Add_Click({Send_Message_Magi -model MAGI2 -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSendM2) 

        $mbtnSendM3 = New-Object System.Windows.Forms.Button 
                $mbtnSendM3.Text="MAGI 3" 
                $mbtnSendM3.Top="685" 
                $mbtnSendM3.Left="247" 
                $mbtnSendM3.Anchor="Left,bottom" 
        $mbtnSendM3.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM3.Add_Click({Send_Message_Magi -model MAGI3 -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSendM3) 

        $mbtnSendOL = New-Object System.Windows.Forms.Button 
                $mbtnSendOL.Text="ARBITOR" 
                $mbtnSendOL.Top="685" 
                $mbtnSendOL.Left="347" 
                $mbtnSendOL.Anchor="Left,bottom" 
        $mbtnSendOL.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendOL.Add_Click({Send_Message_Magi -model ARBITOR -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSendOL) 

        $mbtnSendSeele = New-Object System.Windows.Forms.Button 
                $mbtnSendSeele.Text="SEELE" 
                $mbtnSendSeele.Top="685" 
                $mbtnSendSeele.Left="447" 
                $mbtnSendSeele.Anchor="Left,bottom" 
        $mbtnSendSeele.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendSeele.Add_Click({Send_Message_Seele -Prompt $mtxtSend.text -URI $mtxtURI.Text;$mtxtSend.text = ""}) 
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
                $mlstModels.Height="400"
                $mlstModels.Width="170"
                $mlstModels.SelectionMode = "MultiExtended"
                $mlstModels.Anchor="Left,bottom,top" 
        $MyForm.Controls.Add($mlstModels)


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
