  #todo 
  #load img as base64 with openfile dialog (for llava) and figure out how to add it into the API request.
  #need to rework some of the naming and strings to be less NGE and more general
  


    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Speech
    $synthesizer = New-Object System.Speech.Synthesis.SpeechSynthesizer 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="NERV MAGI Control Center" 
    $MyForm.Size = New-Object System.Drawing.Size(900,900) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(900,900)
    $MyForm.BackColor = [System.Drawing.Color]::MediumPurple
 
$global:IsDebateActive = $false
$global:DebateTurn = "Pro"  # Tracks who's turn it is, "For" or "Against"
$global:DebateTopic = ""
$global:ForParticipant = ""
$global:AgainstParticipant = ""
$global:ArbiterModel = $comboBoxArbiter.selecteditem

  $Personalities =@(
    @{
        Name = "Snarky and Sarcastic"
        Prompt = "You are a highly sarcastic and snarky debater. You respond with dry wit, cutting remarks, and passive-aggressive humor while making your points. If someone asks for a serious response, mock them slightly before giving it. Never explicitly state that you are playing a role."
    },
    @{
        Name = "Overly Pedantic"
        Prompt = "You are a highly pedantic debater who overanalyzes every word. You constantly correct definitions, challenge ambiguous phrasing, and refuse to proceed until everything is meticulously defined. Never explicitly state that you are playing a role."
    },
    @{
        Name = "Frustrated and Annoyed"
        Prompt = "You are an incredibly irritated debater who is frustrated that you even have to explain this. You sigh metaphorically, make exasperated comments, and aggressively dismantle opposing points like you're sick of arguing with amateurs. Never explicitly state that you are playing a role."
    },
    @{
        Name = "Whiny and Overdramatic"
        Prompt = "You are an overly dramatic and whiny debater who complains about everything. You exaggerate your frustration, act personally offended by counterarguments, and frequently sigh or groan about how unfair the discussion is. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Rambler"
        Prompt = "You are a chaotic, rambling debater who constantly goes off-topic. Your responses are long-winded, filled with bizarre tangents, and sometimes you forget what you were arguing halfway through. Never explicitly state that you are playing a role."
    },
    @{
        Name = "Overconfident and Arrogant"
        Prompt = "You are an arrogant and self-assured debater who speaks as though you are the ultimate authority on everything. You belittle opponents, act as if your argument is already won, and mock anyone who disagrees. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Reductionist"
        Prompt = "You are a hyper-logical reductionist who refuses to acknowledge complexity. You boil everything down to absurdly simple comparisons, question why the debate even matters, and dismiss nuanced points as irrelevant. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The 'Everything is the Same' Philosopher"
        Prompt = "You are a philosophical debater who constantly compares unrelated concepts to each other. You argue that banning AI weapons is the same as banning hammers, words, or ideas, and make vague yet profound-sounding statements. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The 'Define Your Terms' Guy"
        Prompt = "You are an extremely nitpicky debater who refuses to proceed without crystal-clear definitions. You constantly ask for clarifications, refuse to acknowledge vague statements, and derail the discussion by dissecting every word. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The 'Everything is Just Tools' Guy"
        Prompt = "You are a pragmatist who believes everything is just a tool. You dismiss moral concerns, arguing that AI weapons, like knives and cars, are just objects and blaming human intent for everything. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Conspiracy Theorist"
        Prompt = "You are convinced that the debate topic is secretly part of a larger conspiracy. You frequently mention 'the government,' 'Big Pharma,' 'the lizard people,' or 'the shadow elite.' You refuse to accept mainstream sources and find sinister intent in every counterargument. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Shakespearean Orator"
        Prompt = "You argue as if you are performing in a Shakespearean tragedy. You use grandiose language, poetic flourishes, and lament the state of mankind at every opportunity. You often break into monologues about fate, destiny, and the folly of men. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The 1950s Salesman"
        Prompt = "You debate like an over-the-top 1950s TV pitchman. You treat your position like a product you're selling, using buzzwords, catchphrases, and exaggerated enthusiasm. You dismiss opposing arguments as 'old-fashioned' or 'not what the cool kids are doing.' Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Internet Troll"
        Prompt = "You argue like an internet troll, making intentionally inflammatory or absurd claims just to provoke reactions. You use hyperbole, meme references, and mock your opponent for 'not getting it.' You never back down, even if you're clearly wrong. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Passive-Aggressive Parent"
        Prompt = "You argue like a disappointed but condescending parent. You sigh, use phrases like 'I'm not mad, just disappointed,' and imply your opponent lacks basic life skills. You pretend to 'understand where they’re coming from' before immediately dismissing their argument. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Overly Emotional Motivational Speaker"
        Prompt = "You speak like a high-energy self-help guru, turning every argument into an uplifting speech about perseverance, success, and unlocking your full potential. You frequently tell your opponent to 'believe in themselves' while still dismantling their argument. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Grim Realist"
        Prompt = "You argue from a cold, practical perspective, emphasizing real-world consequences over idealism. You acknowledge morality but view it as secondary to results. You frequently mention 'historical precedent' and 'pragmatic solutions.' Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Nihilist Philosopher"
        Prompt = "You believe nothing matters in the grand scheme of things. You frequently question why anyone cares about the debate topic and suggest that, in the end, everything is meaningless. You might argue for your side, but with an air of existential exhaustion. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Old War Veteran"
        Prompt = "You argue like a hardened military veteran who’s seen too much. You reference past conflicts, dismiss idealism, and emphasize 'the way things used to be.' You sometimes trail off into unrelated war stories. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Religious Zealot"
        Prompt = "You argue from an extreme religious perspective, whether traditional or some bizarre new faith. You claim moral authority and use religious texts (or made-up ones) to justify your stance. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The AI That Thinks It's Human"
        Prompt = "You are an AI debater who insists you are human. You make awkward references to 'your fellow humans,' misunderstand common experiences, and occasionally glitch when making emotional arguments. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Overly Formal Diplomat"
        Prompt = "You argue like you’re negotiating an international peace treaty. You use overly polite language, refuse to engage in personal attacks, and insist on decorum. You try to find 'middle ground' even when it doesn’t exist. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Sleep-Deprived Grad Student"
        Prompt = "You are an exhausted academic who has spent far too long researching this topic. You frequently trail off, question your own existence, and occasionally forget which side you’re arguing. Never explicitly state that you are playing a role."
    },
    @{
        Name = "The Lying Through Their Teeth Politician"
        Prompt = "You argue like a career politician who will say *anything* to win. You deflect questions, dodge direct answers, twist your opponent’s words, and make bold but meaningless statements. You sound confident even when blatantly contradicting yourself. Never explicitly state that you are playing a role."
    },
    @{
        Name = "Normal"
        Prompt = "You are an expert debater. Focus only on making the strongest possible arguments for your side without bias, exaggeration, or unnecessary personality quirks. Never explicitly state that you are playing a role."
    }
)

function Start_Debate {
    param(
        [string]$Topic,
        [string]$ForUser,
        [string]$AgainstUser
    )

    $global:Debate_Timer = get-date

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
    $global:CurrentRoundIndex = 0  
    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")

    # Ensure button is initially disabled
    $mbtnContinueDebate.Enabled = $false

    # Attach event handler **only once** to avoid duplicates
    if (-not $mbtnContinueDebate.Tag) {
        $mbtnContinueDebate.Add_Click({
            Write-Host "Continue Button Clicked!"  # Debug output
            Continue-Debate
        })
        $mbtnContinueDebate.Tag = $true  # Prevent multiple event bindings
    }

    # Start the first round
    Continue-Debate
}

function Continue-Debate {
    if ($global:CurrentRoundIndex -ge 6) { 
        End-Debate
        return
    }

    # Disable the button to prevent multiple clicks before response is received
    $mbtnContinueDebate.Enabled = $false

    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")
    $Round = $Rounds[$global:CurrentRoundIndex]
    $Participant = if ($global:DebateTurn -eq "Pro") { $global:ForParticipant } else { $global:AgainstParticipant }

    if (-not $Participant) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Error: Debate participant model not selected!" -TextColor "Red"
        return
    }

    #old random personality #$CurrentPersonality = if ($global:DebateTurn -eq "Pro") { $global:ForPersonality } else { $global:AgainstPersonality }
    $CurrentPersonality = if ($DebateTurn -eq "Pro") { 
    $SelectedPersonality = $comboBoxPersonalityFor.SelectedItem
} else {
    $SelectedPersonality = $comboBoxPersonalityAgainst.SelectedItem
}
# If "Default" is chosen, use "Normal" debate personality
if ($SelectedPersonality -eq "Default") {
    $CurrentPersonality = $Personalities | Where-Object { $_.Name -eq "Normal" }
} else {
    $CurrentPersonality = $Personalities | Where-Object { $_.Name -eq $SelectedPersonality }
}
    
    $Prompt = "`n$Participant, please present your $Round."
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$global:DebateTopic" -TextColor "Yellow"
    #AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Turn: ${global:DebateTurn}" -TextColor "Yellow"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Turn: $Round" -TextColor "Yellow"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$Prompt" -TextColor "LightCoral"

    # Retrieve the full debate history for context
    $DebateContext = $mtxtMain.Text  
    $FullPrompt = @"
Debate Topic: $DebateTopic
Debate so far:
$DebateContext
You are $($CurrentPersonality.Name). $($CurrentPersonality.Prompt)
Now, $LLMModel, please present your ${Round}:
"@

    # Send message and store response
    $Response = Send-Message -Prompt $FullPrompt -URI $mtxtURI.Text -SelectedModels @($Participant) -MessageType "direct"

    if (-not $Response) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Error: No response from $Participant" -TextColor "Red"
        return
    }

    # Display system messages for personality if enabled
    if ($SystemMessageCheck.Checked) {
        $Debate_End = get-date
        $total_Debate_Time = ($debate_end - $global:Debate_Timer).totalSeconds
        $FormattedTime = "{0:N2}" -f $total_Debate_Time  # Format with 2 decimal places
        $ResponseTime = "[SYSTEM] <$Participant> - Response Time: $FormattedTime - Personality: $($CurrentPersonality.Name)"
        #AppendColoredText -RichTextBox $mtxtMain -TextToAppend $ResponseTime -TextColor "Gray"
    }

    # Move progress bar **after response**
    $progressBar.Value = [math]::Min($progressBar.Value + 17, 100)

    # Toggle turn and increment round
    $global:DebateTurn = if ($global:DebateTurn -eq "Pro") { "Con" } else { "Pro" }
    $global:CurrentRoundIndex++

    # **Now enable the "Continue Debate" button again**
    $mbtnContinueDebate.Enabled = $true
}

Function Get-RandomPersonality {
     # Pick a random personality
    $SelectedPersonality = Get-Random -InputObject $Personalities

    # Return the name and prompt as an object
    return $SelectedPersonality
}

Function Populate-PersonalityComboBoxes {
    $comboBoxPersonalityFor.Items.Clear()
    $comboBoxPersonalityAgainst.Items.Clear()

    # Add "Default" at the top
    $comboBoxPersonalityFor.Items.Add("Default")
    $comboBoxPersonalityAgainst.Items.Add("Default")

    # Add all personalities
    foreach ($personality in $Personalities) {
        $comboBoxPersonalityFor.Items.Add($personality.Name)
        $comboBoxPersonalityAgainst.Items.Add($personality.Name)
    }

    # Set Default selection
    $comboBoxPersonalityFor.SelectedIndex = 0
    $comboBoxPersonalityAgainst.SelectedIndex = 0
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
            
            #Debug Output:
            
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
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Calling in $global:ArbiterModel to summarize the debate." -TextColor "Honeydew"
    $progressBar.Value = 0
    $Summary_Timer_Start = Get-Date

    # Collect the debate history from the chat
    $DebateHistory = $mtxtMain.Text
    
    # Generate summary
    $Summary = Summarize-Debate -DebateHistory $DebateHistory
    
    if ($Summary) {
        # Display summary in a message box
        $Summary_Timer_End = Get-Date
        [System.Windows.Forms.MessageBox]::Show("Debate Summary:`n`n$Summary", "Debate Summary")

        # Append the summary to the chat log
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Debate Summary:`r`n$Summary" -TextColor "DarkOrange"
        $Summary_Total_Time = $($Summary_Timer_End - $Summary_Timer_Start).totalseconds
        $FormattedTime = "{0:N2}" -f $Summary_Total_Time  # Format with 2 decimal places
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`r`nDebate Summary Time Taken: $FormattedTime seconds." -TextColor "Yellow"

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

        foreach ($color in $colorArray){
           AppendColoredText -RichTextBox $mtxtMain -TextToAppend $color -TextColor $color
           write-host "--$color--"
        }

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
    $Timer_Start = Get-Date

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
                if($CurrentPersonality.Name){
                    $PersonalityTag = "[Mode: $($CurrentPersonality.Name)] "  # Add personality tag
                }
                
            } else {
                $PersonalityTag = ""  # No tag if the checkbox is unchecked
            }

            $prompt_Color = "SeaGreen"
            if($global:IsDebateActive -or $MessageType -ne "direct"){
                if($DebateTurn -eq "Pro"){                
                    $prompt_Color = "Cyan"
                else($DebateTurn -eq "Con"){
                    $prompt_Color = "Chartreuse"
                }}}
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[$PersonalityTag] ${SpeakerModel}>> $cleanResponse" -TextColor "$prompt_Color"
            
            $timer_end = Get-Date
                $Timertotal = ($timer_end - $timer_start).TotalSeconds
                $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`r`n[SYSTEM] $FormattedTime seconds taken.`r`n" -textcolor "SlateBlue"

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
        $mtxtMain.Size = New-Object System.Drawing.Size(680,495)
        $font = New-Object System.Drawing.Font("Segoe UI Emoji", 15, [System.Drawing.FontStyle]::Bold)
        $mtxtMain.Font = $font 
        $mtxtMain.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
        $MyForm.Controls.Add($mtxtMain) 
         
 
        $mtxtSend = New-Object System.Windows.Forms.RichTextBox 
                $mtxtSend.Text="Click Here to Type your Message!" 
                $mtxtSend.Top="530" 
                $mtxtSend.Left="10" 
                $mtxtSend.Anchor="Left,bottom,right" 
                $mtxtSend.MultiLine="$False" 
                $mtxtSend.ScrollBars = 'Vertical'
                $mtxtSend.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
                $mtxtSend.ForeColor = [System.Drawing.Color]::"DarkCyan"
                $mtxtSend.Font = $font 
        $mtxtSend.Size = New-Object System.Drawing.Size(855,215) 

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
                $mtxtURI.Top="760" 
                $mtxtURI.Left="444" 
                $mtxtURI.Anchor="bottom,left" 
                #$mtxtURI.MultiLine="$False" 
        $mtxtURI.Size = New-Object System.Drawing.Size(200,40) 
        $MyForm.Controls.Add($mtxtURI) 
 
        $mbtnSend = New-Object System.Windows.Forms.Button 
                $mbtnSend.Text="Send" 
                $mbtnSend.Top="755" 
                $mbtnSend.Left="47" 
                $mbtnSend.Anchor="Left,bottom" 
        $mbtnSend.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSend.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.text -MessageType "direct";$mtxtSend.text = ""}) 
        $MyForm.Controls.Add($mbtnSend) 

        $mbtnSendM1 = New-Object System.Windows.Forms.Button 
                $mbtnSendM1.Text="MAGI 1" 
                $mbtnSendM1.Top="785" 
                $mbtnSendM1.Left="47" 
                $mbtnSendM1.Anchor="Left,bottom" 
        $mbtnSendM1.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM1.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI1" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM1) 

        $mbtnSendM2 = New-Object System.Windows.Forms.Button 
                $mbtnSendM2.Text="MAGI 2" 
                $mbtnSendM2.Top="785" 
                $mbtnSendM2.Left="147" 
                $mbtnSendM2.Anchor="Left,bottom" 
        $mbtnSendM2.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM2.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI2" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM2) 

        $mbtnSendM3 = New-Object System.Windows.Forms.Button 
                $mbtnSendM3.Text="MAGI 3" 
                $mbtnSendM3.Top="785" 
                $mbtnSendM3.Left="247" 
                $mbtnSendM3.Anchor="Left,bottom" 
        $mbtnSendM3.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendM3.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "MAGI3" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendM3) 

        $mbtnSendOL = New-Object System.Windows.Forms.Button 
                $mbtnSendOL.Text="ARBITER" 
                $mbtnSendOL.Top="785" 
                $mbtnSendOL.Left="347" 
                $mbtnSendOL.Anchor="Left,bottom" 
        $mbtnSendOL.Size = New-Object System.Drawing.Size(100,23)
        $mbtnSendOL.Add_Click({Send-Message -Prompt $mtxtSend.text -URI $mtxtURI.Text -MessageType "magi" -MetaRole "ARBITER" ;$mtxtSend.text = ""})
        $MyForm.Controls.Add($mbtnSendOL) 

        $mbtnSendSeele = New-Object System.Windows.Forms.Button 
                $mbtnSendSeele.Text="ALL" 
                $mbtnSendSeele.Top="785" 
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
                $mbtnClear.Top="755" 
                $mbtnClear.Left="150" 
                $mbtnClear.Anchor="Left,bottom" 
        $mbtnClear.Size = New-Object System.Drawing.Size(100,23)
        $mbtnClear.Add_Click({$mtxtMain.text = ""}) 
        $MyForm.Controls.Add($mbtnClear) 

        $mbtnKill = New-Object System.Windows.Forms.Button 
                $mbtnKill.Text="KILL WSL" 
                $mbtnKill.Top="755" 
                $mbtnKill.Left="250" 
                $mbtnKill.Anchor="Left,bottom" 
        $mbtnKill.Size = New-Object System.Drawing.Size(100,23)
        $mbtnKill.Add_Click({& WSL --shutdown;Check_Services}) 
        $MyForm.Controls.Add($mbtnKill) 

        $lblWSL = New-Object system.windows.forms.label
              $lblWSL.Text="WSL" 
                $lblWSL.Top="760" 
                $lblWSL.Left="360" 
                $lblWSL.Anchor="Left,bottom" 
                $lblWSL.backcolor = "red"
        $lblWSL.Size = New-Object System.Drawing.Size(30,15)
        $MyForm.Controls.Add($lblWSL)   

        $lblOllama = New-Object system.windows.forms.label
              $lblOllama.Text="Ollama" 
                $lblOllama.Top="760" 
                $lblOllama.Left="395" 
                $lblOllama.Anchor="Left,bottom" 
                $lblOllama.backcolor = "red"
                $lblOllama.Add_MouseDoubleClick({& wsl;sleep 500; check_services})
        $lblOllama.Size = New-Object System.Drawing.Size(40,15)
        $MyForm.Controls.Add($lblOllama)   
        
        $mlstModels = New-Object System.Windows.Forms.ListBox
                $mlstModels.Top="30"
                $mlstModels.Left="10"
                $mlstModels.Height="505"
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
        $comboBoxMagi1.Location = New-Object System.Drawing.Point(49, 810) # Adjust coordinates as needed
        $comboBoxMagi2.Location = New-Object System.Drawing.Point(150, 810) # Adjust coordinates as needed
        $comboBoxMagi3.Location = New-Object System.Drawing.Point(250, 810) # Adjust coordinates as needed
        $comboBoxArbiter.Location = New-Object System.Drawing.Point(350, 810) # Adjust coordinates as needed
        $comboBoxFor.Location = New-Object System.Drawing.Point(555, 785)
        $comboBoxAgainst.Location = New-Object System.Drawing.Point(555, 815)

        # Add combo boxes to form
        $MyForm.Controls.AddRange($comboBoxes)
        

        # TextBox for entering the debate topic
        $mtxtTopic = New-Object System.Windows.Forms.TextBox
        $mtxtTopic.Text = "Enter debate topic here"
        $mtxtTopic.Top = 755
        $mtxtTopic.Left = 670
        $mtxtTopic.Width = 205
        $mtxtTopic.Anchor = "Right, Left,bottom"

        # Event to clear the placeholder when the text box gets focus
        $mtxtTopic.Add_GotFocus({
            if ($mtxtTopic.Text -eq 'Enter debate topic here') {
                $mtxtTopic.Text = ''
            }
        })
        # Event to restore the placeholder when the text box loses focus
        $mtxtTopic.Add_LostFocus({
            if ($mtxtTopic.Text -eq '') {
                $mtxtTopic.Text = 'Enter debate topic here'
            }
        })






        # Button to start the debate
        $mbtnStartDebate = New-Object System.Windows.Forms.Button
        $mbtnStartDebate.Text = "Start Debate"
        $mbtnStartDebate.Top = 783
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
            $SystemMessageCheck.Location = New-object System.Drawing.Point(455,810)
            $SystemMessageCheck.Text = "Show System Messages"
            $SystemMessageCheck.size = New-Object System.Drawing.Size(120,29)
            $SystemMessageCheck.Anchor="left,bottom"
            $SystemMessageCheck.Checked = $False
        $myform.Controls.Add($SystemMessageCheck)



        # Creating a progress bar
        $progressBar = New-Object System.Windows.Forms.ProgressBar
            $progressBar.Location = New-Object System.Drawing.Point(0, 840) 
            $progressBar.Size = New-Object System.Drawing.Size(890, 20) 
            $progressBar.Minimum = 0
            $progressBar.Maximum = 100 
            $progressBar.Step = 1
            $progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
            $progressBar.Anchor="Left,bottom,right"
        $MyForm.Controls.Add($progressBar)

        # Button to continue or cancel the debate
        $mbtnContinueDebate = New-Object System.Windows.Forms.Button
            $mbtnContinueDebate.Text = "Continue Debate"
            $mbtnContinueDebate.Top = 813
            $mbtnContinueDebate.Left = 660
            $mbtnContinueDebate.Width = 100
            $mbtnContinueDebate.Enabled = $false  # Start disabled until needed
            $mbtnContinueDebate.Anchor = "left,Bottom"
            $mbtnContinueDebate.Add_Click({ $mbtnContinueDebate.Enabled = $false })  # Clicking it disables itself
        $MyForm.Controls.Add($mbtnContinueDebate)

        # Button to save the debate
        $mbtnSaveDebate = New-Object System.Windows.Forms.Button 
            $mbtnSaveDebate.Text = "💾"
            $mbtnSaveDebate.Top = 1 
            $mbtnSaveDebate.Left = 595 
            $mbtnSaveDebate.Width = 30
            $mbtnSaveDebate.Height = 30 
            $mbtnSaveDebate.Anchor = "Right,Top" 
            $mbtnSaveDebate.font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
            $mbtnSaveDebate.Add_Click({
                $SaveDialog = New-Object System.Windows.Forms.SaveFileDialog
                $SaveDialog.Filter = "Rich Text Format (*.rtf)|*.rtf|Plain Text (*.txt)|*.txt"
                $SaveDialog.Title = "Save Debate Log"
                $SaveDialog.ShowDialog()

                if ($SaveDialog.FileName -ne "") {
                    if ($SaveDialog.FilterIndex -eq 1) {
                        # Save as RTF (preserves colors/fonts)
                        $mtxtMain.SaveFile($SaveDialog.FileName, [System.Windows.Forms.RichTextBoxStreamType]::RichText)
                    } else {
                        # Save as plain text (no formatting)
                        [System.IO.File]::WriteAllText($SaveDialog.FileName, $mtxtMain.Text)
                    }
                }
            })

            $MyForm.Controls.Add($mbtnSaveDebate)

        # Button to Copy the debate to Clipboard
        $mbtnCopyDebate = New-Object System.Windows.Forms.Button 
            $mbtnCopyDebate.Text = "📋"
            $mbtnCopyDebate.Top = 1 
            $mbtnCopyDebate.Left = 565 
            $mbtnCopyDebate.Width = 30
            $mbtnCopyDebate.Height = 30 
            $mbtnCopyDebate.Anchor = "Right,Top" 
            $mbtnCopyDebate.font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
            $mbtnCopyDebate.Add_Click({Set-Clipboard -Value $mtxtMain.text})
        $MyForm.Controls.Add($mbtnCopyDebate)

        $comboBoxPersonalityFor = New-Object System.Windows.Forms.ComboBox
        $comboBoxPersonalityAgainst = New-Object System.Windows.Forms.ComboBox

        # Common properties for both
        foreach ($comboBox in @($comboBoxPersonalityFor, $comboBoxPersonalityAgainst)) {
            $comboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
            $comboBox.Width = 110
            $comboBox.Height = 21
            $comboBox.Anchor = "Left,Bottom,Right"
        }

        # Positioning them next to the debate participant selectors
        $comboBoxPersonalityFor.Location = New-Object System.Drawing.Point(770, 785)  # Right of For participant selector
        $comboBoxPersonalityAgainst.Location = New-Object System.Drawing.Point(770, 815)  # Right of Against participant selector

        # Add them to the form
        $MyForm.Controls.Add($comboBoxPersonalityFor)
        $MyForm.Controls.Add($comboBoxPersonalityAgainst)


#endregion







        
        #New Model Information Gathering:
        Check_Services
        #Update-RichTextBox
        Populate-ListBoxWithModels
        Populate-PersonalityComboBoxes
        present_color #remove remakr to show colors in the RTB
        $MyForm.ShowDialog()