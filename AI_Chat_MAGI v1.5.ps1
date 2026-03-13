  #todo 
  #load img as base64 with openfile dialog (for llava) and figure out how to add it into the API request.
  #Set up some kind of debate mode. Maybe add/reuse some combo boxes to select participants, and have a box for a topic, or use the send box and a special 'start debate' button that clears all the main text and sends instructions/topic and who is for/against.  Then we can take turns and just pass the history.
  #need to rework some of the naming and strings to be less NGE and more general
  #need to finish the debate function  -DONE
  #Add personalities with weighted random and combobox choices for the debates
  #Add a save to RTF or some other doc type
  #add a copy button for the whole list to clipboard


    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Speech
    $synthesizer = New-Object System.Speech.Synthesis.SpeechSynthesizer 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="NERV MAGI Control Center" 
    $MyForm.Size = New-Object System.Drawing.Size(800,800) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(800,800)
    $MyForm.BackColor = [System.Drawing.Color]::MediumPurple
 
$global:IsDebateActive = $false
$global:DebateTurn = "Pro"  # Tracks who's turn it is, "For" or "Against"
$global:DebateTopic = ""
$global:ForParticipant = ""
$global:AgainstParticipant = ""
$global:ArbiterModel = $comboBoxArbiter.selecteditem

function Start_Debate {
    param(
        [string]$Topic,
        [string]$ForUser,
        [string]$AgainstUser
    )



    [System.Media.SystemSounds]::Beep.Play()  # Beep when function starts
   # [System.Windows.Forms.MessageBox]::Show("Start_Debate Triggered!", "Debug")

    # Debugging output
    #Write-Host "START_DEBATE Called with Topic: $Topic, For: $ForUser, Against: $AgainstUser"

    # Assign random personalities to each participant
    $global:ForPersonality = Get-RandomPersonality
    $global:AgainstPersonality = Get-RandomPersonality

    # Ensure selections are stored properly
    $global:ForParticipant = "$($comboBoxFor.SelectedItem)"
    $global:AgainstParticipant = "$($comboBoxAgainst.SelectedItem)"

    # Debugging check
    #Write-Host "Selected Participants | For: $global:ForParticipant | Against: $global:AgainstParticipant"
    #[System.Windows.Forms.MessageBox]::Show("For: $global:ForParticipant, Against: $global:AgainstParticipant", "Debug")

    # If selections are missing, prevent debate from starting
    if (-not $global:ForParticipant -or -not $global:AgainstParticipant) {
        [System.Windows.Forms.MessageBox]::Show("Error: Both debate participants must be selected!", "Debate Error")
        return
    }

    $global:IsDebateActive = $true
    $global:DebateTurn = "Pro"
    $global:DebateTopic = $Topic
    $global:ArbiterModel = $comboBoxArbiter.SelectedItem

    if (-not $global:ArbiterModel) {
        [System.Windows.Forms.MessageBox]::Show("No Arbiter Model Selected! Please choose one.", "Error")
        return
    }

    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate started on topic: $Topic" -TextColor "MediumSlateBlue"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$global:ForParticipant is arguing FOR, $global:AgainstParticipant is arguing AGAINST" -TextColor "MediumAquamarine"

    Run-DebateLoop
}



function Run-DebateLoop {
    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")

    #Write-Host "RUNDEBATE Started"
    #[System.Windows.Forms.MessageBox]::Show("Run-DebateLoop Triggered!", "Debug")

    foreach ($Round in $Rounds) {
        $LLMModel = if ($global:DebateTurn -eq "Pro") { $global:ForParticipant } else { $global:AgainstParticipant }
        if (-not $LLMModel) {
            [System.Windows.Forms.MessageBox]::Show("Error: Debate participant model not selected!", "Debate Error")
            return
        }

        # Debugging: Confirm who's speaking
        Write-Host "Turn: ${global:DebateTurn} | Model: ${LLMModel} | Round: ${Round}"

        # Display prompt in chat **only once**
        $Prompt = "`n${LLMModel}, please present your $Round."
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Turn: ${global:DebateTurn}" -TextColor "Yellow"
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt" -TextColor "LightCoral"

        # ✅ Call `Send-Message` once and store response
        $Response = $null

        $DebateContext = $mtxtMain.Text  # Get all previous messages
        
        # Select the correct personality based on turn
        $CurrentPersonality = if ($global:DebateTurn -eq "Pro") { $global:ForPersonality } else { $global:AgainstPersonality }


$FullPrompt = @"
Debate Topic: $global:DebateTopic
Debate so far:
$DebateContext
You are $($CurrentPersonality.Name). $($CurrentPersonality.Prompt)
Now, $LLMModel, please present your ${Round}:
"@

        $Response = Send-Message -Prompt $FullPrompt -URI $mtxtURI.Text -SelectedModels @($LLMModel) -MessageType "direct"


        if (-not $Response) {
            Write-Host "No response from ${LLMModel}, skipping turn."
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Error: No response from $LLMModel" -TextColor "Red"
            break
        }

        # Confirm continuation
        $Result = [System.Windows.Forms.MessageBox]::Show("Continue debate?", "Debate Control", [System.Windows.Forms.MessageBoxButtons]::OKCancel)
        
        if ($Result -ne "OK") {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate manually stopped." -TextColor "Red"
            $global:IsDebateActive = $false  # Mark the debate as inactive
            $progressBar.Value = [math]::Min(0, 100)
            return  # ⬅️ Ensure the entire function exits immediately!
        }

        
        # Toggle turn
        $progressBar.Value = [math]::Min($progressBar.Value + 17, 100)
        $global:DebateTurn = if ($global:DebateTurn -eq "Pro") { "Con" } else { "Pro" }
    }

    End-Debate
}

Function Get-RandomPersonality {
    $Personalities = @(
        @{
            Name = "Snarky and Sarcastic"
            Prompt = "You are a highly sarcastic and snarky debater. You respond with dry wit, cutting remarks, and passive-aggressive humor while making your points. If someone asks for a serious response, mock them slightly before giving it."
        },
        @{
            Name = "Overly Pedantic"
            Prompt = "You are a highly pedantic debater who overanalyzes every word. You constantly correct definitions, challenge ambiguous phrasing, and refuse to proceed until everything is meticulously defined."
        },
        @{
            Name = "Frustrated and Annoyed"
            Prompt = "You are an incredibly irritated debater who is frustrated that you even have to explain this. You sigh metaphorically, make exasperated comments, and aggressively dismantle opposing points like you're sick of arguing with amateurs."
        },
        @{
            Name = "Whiny and Overdramatic"
            Prompt = "You are an overly dramatic and whiny debater who complains about everything. You exaggerate your frustration, act personally offended by counterarguments, and frequently sigh or groan about how unfair the discussion is."
        },
        @{
            Name = "The Rambler"
            Prompt = "You are a chaotic, rambling debater who constantly goes off-topic. Your responses are long-winded, filled with bizarre tangents, and sometimes you forget what you were arguing halfway through."
        },
        @{
            Name = "Overconfident and Arrogant"
            Prompt = "You are an arrogant and self-assured debater who speaks as though you are the ultimate authority on everything. You belittle opponents, act as if your argument is already won, and mock anyone who disagrees."
        },
        @{
            Name = "The Reductionist"
            Prompt = "You are a hyper-logical reductionist who refuses to acknowledge complexity. You boil everything down to absurdly simple comparisons, question why the debate even matters, and dismiss nuanced points as irrelevant."
        },
        @{
            Name = "The 'Everything is the Same' Philosopher"
            Prompt = "You are a philosophical debater who constantly compares unrelated concepts to each other. You argue that banning AI weapons is the same as banning hammers, words, or ideas, and make vague yet profound-sounding statements."
        },
        @{
            Name = "The 'Define Your Terms' Guy"
            Prompt = "You are an extremely nitpicky debater who refuses to proceed without crystal-clear definitions. You constantly ask for clarifications, refuse to acknowledge vague statements, and derail the discussion by dissecting every word."
        },
        @{
            Name = "The 'Everything is Just Tools' Guy"
            Prompt = "You are a pragmatist who believes everything is just a tool. You dismiss moral concerns, arguing that AI weapons, like knives and cars, are just objects and blaming human intent for everything."
        }
    )

    # Pick a random personality
    $SelectedPersonality = Get-Random -InputObject $Personalities

    # Return the name and prompt as an object
    return $SelectedPersonality
}

function Call-LLM {
    param(
        [string]$Model,
        [string]$Prompt
    )

    if (-not $Model) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No model specified for Call-LLM!" -TextColor "Red"
        return $null
    }

    # Debugging Output
    Write-Host "Calling LLM Model: $Model"

    $Body = @{
        model = $Model
        prompt = $Prompt
        stream = $false
    } | ConvertTo-Json -Depth 3

    try {
        $Response = Invoke-WebRequest -Method POST -Body $Body -Uri "http://localhost:11434/api/generate" -ContentType "application/json"
        $Result = $Response.Content | ConvertFrom-Json

        if ($Result.response) {
            return $Result.response -join "`n"
        } else {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No response from LLM!" -TextColor "Red"
            return $null
        }
    } catch {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] LLM Call Failed: $_" -TextColor "Red"
        return $null
    }
}

function End-Debate {
    $global:IsDebateActive = $false
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate on topic '$DebateTopic' has ended!" -TextColor "Red"
    $progressBar.Value = 0

    # Collect the debate history from the chat
    $DebateHistory = $mtxtMain.Text
    
    # Generate summary
    $Summary = Summarize-Debate -DebateHistory $DebateHistory
    
    if ($Summary) {
        # Display summary in a message box
        [System.Windows.Forms.MessageBox]::Show("Debate Summary:`n`n$Summary", "Debate Summary")

        # Append the summary to the chat log
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate Summary:`r`n$Summary" -TextColor "DarkOrange"
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Error generating debate summary." -TextColor "Red"
    }

    # Reset debate topic and participants
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""
}

function Summarize-Debate {
    param(
        [string]$DebateHistory
    )

    if (-not $global:ArbiterModel) {
    [System.Windows.Forms.MessageBox]::Show("Error: No arbiter model selected!", "Debate Error")
    return "Error: No arbiter model"
}


    $Prompt = @"
Act as a neutral debate arbiter. Summarize the key arguments made by both sides so far.
Extract only the most critical points to maintain context while reducing token usage.
Ensure fairness and neutrality.

Debate History:
$DebateHistory

Provide a condensed summary:
"@
    
    $Summary = Call-LLM -Model $ArbiterModel -Prompt $Prompt
    return $Summary
}

function Manage-DebateHistory {
    param(
        [ref]$DebateHistory
    )
    if ($DebateHistory.Value.Length -gt 5000) {
        $Summary = Summarize-Debate -DebateHistory $DebateHistory.Value
        $DebateHistory.Value = "Summarized so far: `n$Summary"
    }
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
        $colorArray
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
        [string[]]$SelectedModels = @(),
        [string]$MessageType = "direct",
        [string]$MetaRole = ""
    )

    # If in debate mode, use the correct speaker
    $SpeakerModel = if ($global:IsDebateActive) {
        if ($global:DebateTurn -eq "Pro") { $global:ForParticipant } else { $global:AgainstParticipant }
    } else {
        $mlstModels.SelectedItem
    }

    # Ensure we have a valid speaker
    if (-not $SpeakerModel) {
        [System.Windows.Forms.MessageBox]::Show("Error: No model selected for sending message!", "Error")
        return $null
    }

    # Debug: Ensure the correct model is speaking
    Write-Host "Sending message to: ${SpeakerModel}"

    # Prepare request body
    $body = @{
        model = $SpeakerModel
        #prompt = "<#Prompt:$Prompt#>"
        prompt = $Prompt
        stream = $false
    } | ConvertTo-Json -Depth 3

    
if (-not $global:IsDebateActive -or $MessageType -ne "direct") {
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "User>> $SpeakerModel" -TextColor "MediumOrchid"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt`r`n" -TextColor "Orchid"
}
    $MyForm.Refresh()

    Try {
        $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
        $result = $response.Content | ConvertFrom-Json
        if ($result.response) {
if ($result.response) {
    $cleanResponse = $result.response -join "`n"  # Ensures multi-line responses display correctly


            # Check if SystemMessageCheck is enabled
            if ($SystemMessageCheck.Checked) {
                $PersonalityTag = "[Mode: $($CurrentPersonality.Name)] "  # Add personality tag
            } else {
                $PersonalityTag = ""  # No tag if the checkbox is unchecked
            }

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "${SpeakerModel}>> $PersonalityTag$cleanResponse" -TextColor "MediumSeaGreen"




}
            return $result.response  # ✅ Return response to prevent double requests
        } else {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM]Error: No response data!" -TextColor "Red"
            return $null
        }
    } Catch {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM]Error: $_`r`n`r`n" -TextColor "Red"
        return $null
    }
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



#region FormGeneration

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
        $mbtnStartDebate.Width = 100
        $mbtnStartDebate.Anchor = "Bottom,left"
$mbtnStartDebate.Add_Click({
    # Force ComboBox selection refresh
    $comboBoxFor.Refresh()
    $comboBoxAgainst.Refresh()

    $Topic = $mtxtTopic.Text
    $ForUser = $comboBoxFor.SelectedItem
    $AgainstUser = $comboBoxAgainst.SelectedItem

    # Debugging Output
    #Write-Host "Button Clicked! Topic: $Topic, For: $ForUser, Against: $AgainstUser"
    #[System.Windows.Forms.MessageBox]::Show("Start Debate Button Clicked! Topic: $Topic, For: $ForUser, Against: $AgainstUser", "Debug")

    # Check if both participants are actually selected
    if (-not $ForUser -or -not $AgainstUser) {
        [System.Windows.Forms.MessageBox]::Show("Please select both participants and enter a topic.", "Error")
        return
    }

    Start_Debate -Topic $Topic -ForUser $ForUser -AgainstUser $AgainstUser
})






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
            $SystemMessageCheck.Location = New-object System.Drawing.Point(455,710)
            $SystemMessageCheck.Text = "Show System Messages"
            $SystemMessageCheck.size = New-Object System.Drawing.Size(120,29)
            $SystemMessageCheck.Anchor="left,bottom"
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

        # Button to continue or cancel the debate
        $mbtnContinueDebate = New-Object System.Windows.Forms.Button
        $mbtnContinueDebate.Text = "Continue Debate"
        $mbtnContinueDebate.Top = 713  # 35px below Start Debate
        $mbtnContinueDebate.Left = 660
        $mbtnContinueDebate.Width = 100
        $mbtnContinueDebate.Anchor = "Bottom,left"
        $mbtnContinueDebate.Enabled = $false  # Initially disabled

        $mbtnContinueDebate.Add_Click({
    if ($global:IsDebateActive) {
        # Cancel debate
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate manually stopped." -TextColor "Red"
        End-Debate
    } else {
        # Continue debate
        Run-DebateLoop
    }
})

$myForm.Controls.Add($mbtnContinueDebate)

#endregion

        foreach ($color in $colorArray){
           #AppendColoredText -RichTextBox $mtxtMain -TextToAppend $color -TextColor $color
           #write-host $color
        }



        present_color
        #New Model Information Gathering:
        Check_Services
        #Update-RichTextBox
        Populate-ListBoxWithModels
    
        #present_color #remove remakr to show colors in the RTB
        $MyForm.ShowDialog()