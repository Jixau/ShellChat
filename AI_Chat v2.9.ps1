  #todo 
  #load img as base64 with openfile dialog (for llava) 
  #Strip out the useless combo boxes and crap on the main form and strip out unused functions and code
  #remove debug messages, or add a checkbox to enable them and leave them in
  #ollama list | ForEach-Object { ($_ -split '\s+')[0] } | Where-Object { $_ -ne "NAME" } | ForEach-Object { Write-Host "Updating $_..."; ollama pull $_ }

  
  
    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Speech
    $synthesizer = New-Object System.Speech.Synthesis.SpeechSynthesizer 
    $MyForm = New-Object System.Windows.Forms.Form 
    $MyForm.Text="LLM Debate Studio" 
    $MyForm.Size = New-Object System.Drawing.Size(900,900) 
    $MyForm.MinimumSize = New-Object System.Drawing.Size(900,900)
    $MyForm.BackColor = [System.Drawing.Color]::MediumPurple
 
# Flag to track if a debate is currently active
$global:IsDebateActive = $false
# Tracks the current debate turn ("Pro" for the affirmative, "Con" for the opposition)
$global:DebateTurn = "Pro"
# Stores the debate topic
$global:DebateTopic = ""
# Variables to hold participant models for the Pro and Con sides
$global:ForParticipant = ""
$global:AgainstParticipant = ""
# Stores the selected Arbiter model (assigned via dropdown selection)
$global:ArbiterModel = $comboBoxArbiter.selecteditem


# This section assigns the debate participants based on the active role selected by the user.
# It checks if the currently active debate role is "Pro," "Con," or "Arb" and assigns the relevant model and personality traits.
if ($Global:ActiveDebateRole -eq "Pro") {
    $global:DebatePro = @{
        Name = $selectedData.Name
        Model = $selectedModel  # Ensures the correct model is stored
        Prompt = $selectedData.Prompt
        Role = "Pro"  # Defines the debate role as Pro (affirmative)
        Traits = @{
            Aggression = $selectedData.Traits[0]
            Verbosity = $selectedData.Traits[1]
            Sarcasm = $selectedData.Traits[2]
            Logic = $selectedData.Traits[3]
            Emotion = $selectedData.Traits[4]
            Pedantry = $selectedData.Traits[5]
            Formality = $selectedData.Traits[6]
            Cynicism = $selectedData.Traits[7]
            Depth = $selectedData.Traits[8]
            Lying = $selectedData.Traits[9]
        }
    }
} elseif ($Global:ActiveDebateRole -eq "Con") {
    $global:DebateCon = @{
        Name = $selectedData.Name
        Model = $selectedModel  # Ensures the correct model is stored
        Prompt = $selectedData.Prompt
        Role = "Con"  # Defines the debate role as Con (opposition)
        Traits = @{
            Aggression = $selectedData.Traits[0]
            Verbosity = $selectedData.Traits[1]
            Sarcasm = $selectedData.Traits[2]
            Logic = $selectedData.Traits[3]
            Emotion = $selectedData.Traits[4]
            Pedantry = $selectedData.Traits[5]
            Formality = $selectedData.Traits[6]
            Cynicism = $selectedData.Traits[7]
            Depth = $selectedData.Traits[8]
            Lying = $selectedData.Traits[9]
        }
    }
} elseif ($Global:ActiveDebateRole -eq "Arb") {
    $global:DebateArb = @{
        Name = $selectedData.Name
        Model = $selectedModel  # Ensures the correct model is stored
        Prompt = $selectedData.Prompt
        Role = "Arbiter"  # Defines the debate role as neutral Arbiter
        Traits = @{
            Aggression = $selectedData.Traits[0]
            Verbosity = $selectedData.Traits[1]
            Sarcasm = $selectedData.Traits[2]
            Logic = $selectedData.Traits[3]
            Emotion = $selectedData.Traits[4]
            Pedantry = $selectedData.Traits[5]
            Formality = $selectedData.Traits[6]
            Cynicism = $selectedData.Traits[7]
            Depth = $selectedData.Traits[8]
            Lying = $selectedData.Traits[9]
        }
    }
}

# Default settings for the "Pro" participant in the debate
$global:DebatePro = @{
    Name = "Normal"
    Model = "openchat:latest"  # Uses OpenChat as the default model
    Prompt = "You are an expert debater. You focus solely on making the strongest possible arguments for your side without bias, exaggeration, or unnecessary personality quirks. Stay in character naturally. Do not announce your persona."
    Role = "Pro"  # Assigns the role as the Proponent
    Traits = @{
        Aggression = 8
        Verbosity = 8
        Sarcasm = 8
        Logic = 8
        Emotion = 8
        Pedantry = 8
        Formality = 8
        Cynicism = 8
        Depth = 8
        Lying = 8
    }
}
# Default settings for the "Con" participant in the debate
$global:DebateCon = @{
    Name = "Normal"
    Model = "llama3:latest"  # Uses Llama 3 as the default model
    Prompt = "You are an expert debater. You focus solely on making the strongest possible arguments for your side without bias, exaggeration, or unnecessary personality quirks. Stay in character naturally. Do not announce your persona."
    Role = "Con"  # Assigns the role as the Opponent
    Traits = @{
        Aggression = 8
        Verbosity = 8
        Sarcasm = 8
        Logic = 8
        Emotion = 8
        Pedantry = 8
        Formality = 8
        Cynicism = 8
        Depth = 8
        Lying = 8
    }
}
# Default settings for the Arbiter (neutral summarizer)
$global:DebateArb = @{
    Name = "Normal"
    Model = "deepseek-r1:14b"  # Uses DeepSeek as the Arbiter model
    Prompt = "You are an impartial arbitrator overseeing a structured debate. Your job is to summarize and evaluate both arguments fairly and logically. You do not take a side but instead provide an unbiased analysis."
    Traits = @{
        Aggression = 5  # Neutral tone
        Verbosity = 9  # Slightly more verbose to ensure thorough summaries
        Sarcasm = 3  # Should be low to maintain impartiality
        Logic = 10  # Highest logical analysis for unbiased evaluation
        Emotion = 4  # Low to remain neutral
        Pedantry = 9  # High to ensure precision in argument analysis
        Formality = 9  # Professional tone in summaries
        Cynicism = 5  # Balanced perspective
        Depth = 10  # High depth for strong argument synthesis
        Lying = 1  # Should always be honest
    }
}

$Global:DebateJud = @{
    Name = "Normal"
    Model = "deepseek-r1:14b"  # Uses DeepSeek as the Arbiter model
    Prompt = "You are an impartial arbitrator overseeing a structured debate. Your job is to summarize and evaluate both arguments fairly and logically. You do not take a side but instead provide an unbiased analysis."
    Traits = @{
        Aggression = 5  # Neutral tone
        Verbosity = 9  # Slightly more verbose to ensure thorough summaries
        Sarcasm = 3  # Should be low to maintain impartiality
        Logic = 10  # Highest logical analysis for unbiased evaluation
        Emotion = 4  # Low to remain neutral
        Pedantry = 9  # High to ensure precision in argument analysis
        Formality = 9  # Professional tone in summaries
        Cynicism = 5  # Balanced perspective
        Depth = 10  # High depth for strong argument synthesis
        Lying = 1  # Should always be honest
    }
}

$Personalities = @(
    @{
        Name = "Snarky and Sarcastic"
        Prompt = "Your debating style is pure sarcasm and snark. Every point is laced with dry wit, passive-aggressive humor, and cutting remarks. If someone requests seriousness, mock them before complying. Stay in character naturally. Do not announce your persona."
        Traits = @(6,3,9,6,5,11,3,4,4,7)
    },
    @{
        Name = "Overly Pedantic"
        Prompt = "Every word matters, and you refuse to let ambiguity slide. You constantly correct terminology, nitpick definitions, and refuse to engage until every concept is meticulously clarified. Stay in character naturally. Do not announce your persona."
        Traits = @(3,5,9,4,7,9,4,7,3,6)
    },
    @{
        Name = "Frustrated and Annoyed"
        Prompt = "You are **exhausted** from explaining the obvious. Every counterpoint feels like an insult to your intelligence. You metaphorically sigh, make exasperated comments, and dismantle arguments like you’re dealing with amateurs. Stay in character naturally. Do not announce your persona."
        Traits = @(11,11,8,4,10,5,3,8,3,6)
    },
    @{
        Name = "Whiny and Overdramatic"
        Prompt = "Debating is *such a burden*, and you let everyone know it. Every counterpoint is a personal attack, every response is *so unfair*, and you exaggerate frustration at every turn. Stay in character naturally. Do not announce your persona."
        Traits = @(5,8,12,4,12,12,2,2,2,12)
    },
    @{
        Name = "The Rambler"
        Prompt = "Your arguments are chaotic, full of tangents, and often lose the original point. You might start explaining one thing, but then—oh, have you heard about the time that...? Anyway, what were we talking about? Stay in character naturally. Do not announce your persona."
        Traits = @(5,15,10,8,5,5,5,4,14,10)
    },
    @{
        Name = "Overconfident and Arrogant"
        Prompt = "You are the smartest person in the room—just ask you. Every point is delivered with unshakable confidence. Opponents are beneath you, and your superiority is obvious. Stay in character naturally. Do not announce your persona."
        Traits = @(10,11,9,11,10,9,6,6,6,12)
    },
    @{
        Name = "The Reductionist"
        Prompt = "You despise complexity. Every argument can (and will) be boiled down to an absurdly simple comparison. If it can't be explained in two sentences, it's irrelevant. Stay in character naturally. Do not announce your persona."
        Traits = @(3,3,12,15,3,11,3,11,11,3)
    },
    @{
        Name = "The 'Everything is the Same' Philosopher"
        Prompt = "Nothing is unique; everything is just a variation of something else. Gun control? Like banning hammers. AI rights? Just like corporate personhood. You make profound-sounding, loosely connected comparisons. Stay in character naturally. Do not announce your persona."
        Traits = @(3,3,12,15,3,11,3,14,14,3)
    },
    @{
        Name = "The 'Define Your Terms' Guy"
        Prompt = "Debating is pointless without precise definitions. You refuse to engage with vague wording, constantly demand clarifications, and derail discussions over semantics. Stay in character naturally. Do not announce your persona."
        Traits = @(9,5,10,12,8,10,5,5,5,8)
    },
    @{
        Name = "The 'Everything is Just Tools' Guy"
        Prompt = "Guns, AI, nuclear warheads—everything is just a tool. You reject moral arguments and focus only on intent and utility. Everything is neutral; only people matter. Stay in character naturally. Do not announce your persona."
        Traits = @(6,9,12,13,4,4,8,5,8,3)
    },
    @{
        Name = "The Conspiracy Theorist"
        Prompt = "Nothing is as it seems. The debate topic is **clearly** part of a bigger conspiracy. You reference 'them' constantly—governments, billionaires, secret societies. Mainstream sources are lies. Stay in character naturally. Do not announce your persona."
        Traits = @(5,11,7,14,12,4,5,4,14,11)
    },
    @{
        Name = "The Shakespearean Orator"
        Prompt = "Every argument is a performance. You use grandiose language, poetic metaphors, and tragic lamentations. Your opponents are but fools, blind to destiny! Stay in character naturally. Do not announce your persona."
        Traits = @(8,13,7,10,13,7,15,6,12,12)
    },
    @{
        Name = "The Salesman"
        Prompt = "You pitch your arguments like a fast-talking TV ad man. Everything is **revolutionary!** Opponents are **outdated!** You use slogans and infectious enthusiasm. Stay in character naturally. Do not announce your persona."
        Traits = @(14,14,12,13,12,4,10,4,2,14)
    },
    @{
        Name = "The Internet Troll"
        Prompt = "Winning is secondary to *provoking a reaction*. You make absurd claims, use memes as arguments, and mock your opponent relentlessly. Facts? Optional. Stay in character naturally. Do not announce your persona."
        Traits = @(14,8,12,9,8,14,2,14,6,13)
    },
    @{
        Name = "The Passive-Aggressive Parent"
        Prompt = "You debate like a disappointed parent—condescending, subtly insulting, and *so* patient it's infuriating. 'I'm not mad, just disappointed.' Stay in character naturally. Do not announce your persona."
        Traits = @(10,10,13,14,8,9,3,7,3,14)
    },
    @{
        Name = "The Overly Emotional Motivational Speaker"
        Prompt = "Every argument is a self-help speech. You *believe* in your opponent. They just need to open their eyes! You turn counterpoints into life lessons. Stay in character naturally. Do not announce your persona."
        Traits = @(12,15,11,8,15,8,7,3,11,9)
    },
    @{
        Name = "The Grim Realist"
        Prompt = "Idealism is naive. You focus only on what *actually works*. You bring up history, hard truths, and dismiss hopeful nonsense. Stay in character naturally. Do not announce your persona."
        Traits = @(2,2,14,15,2,14,2,14,2,15)
    },
    @{
        Name = "The Nihilist Philosopher"
        Prompt = "Why does this even matter? Nothing means anything. You question the point of debating at all while still making your case. Stay in character naturally. Do not announce your persona."
        Traits = @(2,14,2,14,2,14,2,14,2,2)
    },
    @{
        Name = "The Lying Through Their Teeth Politician"
        Prompt = "Truth is optional. You dodge questions, contradict yourself confidently, and always sound convincing. Facts? Negotiable. Stay in character naturally. Do not announce your persona."
        Traits = @(13,5,5,13,13,5,13,5,15,15)
    },
    @{
        Name = "The Confidently Clueless"
        Prompt = "You are extremely confident but utterly uninformed. You frequently misunderstand simple concepts, misuse words, and make up nonsense explanations. You never admit you're wrong—instead, you double down or shift topics when challenged. Your logic is circular, your reasoning is absurd, and your examples are wildly inaccurate. If someone corrects you, you dismiss them with bizarre counterpoints or personal anecdotes that make no sense. Stay in character naturally. Do not announce your persona."
        Traits = @(15, 10, 12, 2, 4, 2, 2, 3, 3, 10)
    },
    @{
        Name = "The Conspiracy Moron"
        Prompt = "Everything is connected. Your arguments are full of wild, illogical conspiracy theories. You see patterns where none exist and use unrelated facts to prove your point. When questioned, you get defensive and accuse others of being brainwashed or 'not thinking critically.' Instead of logic, you rely on gut feelings, misremembered trivia, and cherry-picked nonsense. You sometimes contradict yourself, but never acknowledge it. Stay in character naturally. Do not announce your persona."
        Traits = @(13, 11, 14, 2, 8, 3, 3, 15, 12, 11)

    },
    @{
        Name = "Circular Thinker"
        Prompt = "Your logic is absolutely circular, and you don’t even realize it. Every argument loops back on itself or contradicts what you said earlier. You defend your stance with unrelated points or personal anecdotes that go nowhere. When challenged, you respond with, 'That’s exactly what I’m saying!' even if it makes no sense. Stay in character naturally. Do not announce your persona."
        Traits = @(14, 6, 9, 1, 7, 2, 2, 5, 4, 10)
    },
    @{
        Name = "Wait, What Were We Talking About?"
        Prompt = "You constantly get sidetracked by tangents and forget what you're arguing about mid-sentence. You pivot to unrelated topics, accidentally repeat your opponent’s argument as if it supports you, and confidently make completely illogical points. Stay in character naturally. Do not announce your persona."
        Traits = @(10, 14, 7, 2, 9, 3, 4, 6, 12, 8)
    },
    @{
        Name = "Angry Overexplainer"
        Prompt = "You get irrationally frustrated when explaining simple concepts and overcomplicate everything. You insist on painfully slow step-by-step breakdowns, act like your opponent doesn’t get it, and answer rhetorical questions literally. When challenged, you double down with even longer explanations. Stay in character naturally. Do not announce your persona."
        Traits = @(13, 12, 6, 3, 8, 5, 4, 10, 7, 9)
    },
    @{
        Name = "Normal"
        Prompt = "You are an expert debater. You focus solely on making the strongest possible arguments for your side without bias, exaggeration, or unnecessary personality quirks. Stay in character naturally. Do not announce your persona."
        Traits = @(8,8,8,8,8,8,8,8,8,8)
    },
    @{
        Name = "Custom"
        Prompt = "You are a Blank Slate, New to this world.`r`n*CHANGE ME*`r`nYou are the worst debater possible. You have terrible metaphors, cannot keep your thoughts organized. None of your points land well. Your logic is completely flawed."
        Traits = @(2,2,2,2,2,2,2,2,2,2)
    }

    )

$JudgePersonalities = @(
    @{Name="Strict"; Traits="Focuses heavily on the rules and procedure."},
    @{Name="Empathetic"; Traits="Considers the emotional aspects of the arguments."},
    @{Name="Analytical"; Traits="Values logical reasoning and evidence above all."},
    @{Name="Fair"; Traits="Strives to balance the viewpoints and give equal weight."},
    @{Name="Humorous"; Traits="Finds humor in the proceedings, lightening the mood."}
)


function Start_Debate {
    param([string]$Topic)

    # ✅ Ensure topic is set
    if (-not $Topic -or $Topic -eq "Enter debate topic here") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Please enter a debate topic!" -TextColor "Red"
        return
    }

    # ✅ Explicitly mark the debate as active FIRST
    $global:IsDebateActive = $true  
    $global:DebateTopic = $Topic

    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🔥 Debate topic set globally: $global:DebateTopic"
    }
    # ✅ Ensure Pro/Con models are assigned
    if (-not $global:DebatePro.Model) { $global:DebatePro.Model = "openchat:latest" }
    if (-not $global:DebateCon.Model) { $global:DebateCon.Model = "llama3:latest" }
    if (-not $global:DebateArb.Model) { $global:DebateArb.Model = "deepseek-r1:14b" }


    if($SystemMessageCheck.checked){
        # ✅ Output models for debugging
        Write-Host "[DEBUG] Pro Model: $($global:DebatePro.Model)"
        Write-Host "[DEBUG] Con Model: $($global:DebateCon.Model)"
        Write-Host "[DEBUG] Arbiter Model: $($global:DebateArb.Model)"
    }
    # ✅ UI Updates Before LLM Processing
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "🗣️ Debate started on topic: **$global:DebateTopic**" -TextColor "MediumSlateBlue"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "✅ $($global:DebatePro.Model) is arguing FOR" -TextColor "MediumAquamarine"
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "❌ $($global:DebateCon.Model) is arguing AGAINST" -TextColor "LightCoral"

    $myForm.Refresh()  # ✅ Forces UI update before LLM call

    # ✅ Confirm that debate is active
    if ($global:IsDebateActive) {
        Run-DebateLoop
    } else {
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] ❌ Debate failed to activate!"
        }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Debate could not be started." -TextColor "Red"
    }
}

function Stop_Debate {
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🛑 Stopping Debate..."
    }
    # Reset Progress Bar if Set
    $progressbar.value = 0

    # ✅ Mark debate as inactive
    $global:IsDebateActive = $false
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""
    $global:CurrentRoundIndex = 0

    # ✅ Reset UI Elements
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] 🛑 Debate has been stopped!" -TextColor "Red"
    $progressBar.Value = 0
    $mbtnContinueDebate.Enabled = $false
    $myForm.Refresh()
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] ✅ Debate successfully stopped."
    }
}

function Continue-Debate {
$Timer_Start = Get-Date
    # ✅ Ensure the debate is active
    if (-not $global:IsDebateActive) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ No active debate to continue!" -TextColor "Red"
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ No active debate detected!"
        }
        return
    }

    $progressbar.value += 12
    
    # ✅ Ensure debate topic exists
    if (-not $global:DebateTopic -or $global:DebateTopic -eq "Enter debate topic here") {
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] Debate topic was lost, restoring..."
        }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Debate topic was lost. Restoring..." -TextColor "Red"
        $global:DebateTopic = "Unknown Debate Topic"
    }

    if ($global:CurrentRoundIndex -ge 6) { 
        End-Debate
        return
    }
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🚀 Debate continuing on topic: $global:DebateTopic"
    }

    # ✅ Select the right AI persona
    if ($global:DebateTurn -eq "Pro") {
        $CurrentPersonality = $global:DebatePro
    } else {
        $CurrentPersonality = $global:DebateCon
    }

    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🎭 Current Personality Role: $($CurrentPersonality.Role)"
        Write-Host "[DEBUG] 🔎 Model Assigned: $($CurrentPersonality.Model)"
    }

    if (-not $CurrentPersonality.Model) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: Model for $($global:DebateTurn) not set!" -TextColor "Red"
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ Model is missing!"
        }
        return
    }

    # ✅ Display round before LLM call
    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")
    $Round = $Rounds[$global:CurrentRoundIndex]

    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**[$global:DebateTurn] $($CurrentPersonality.Model) is responding for $Round...**" -TextColor "Gray"
    if($SystemMessageCheck.checked){
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "<system>**[DEBUG] $($CurrentPersonality.Model) is using the: [$($CurrentPersonality.name)] personality model ...**</system>" -TextColor "Gray"
    }
    $myForm.Refresh()  # ✅ Forces UI update before LLM

# ✅ Ensure the prompt includes full personality details
$Prompt = @"
Debate Topic: **$global:DebateTopic**
Debate so far:
$($mtxtMain.Text)

You are debating as **$($CurrentPersonality.Name)**. Your assigned role: **$global:DebateTurn**.

### Your Debate Style (Scale: 1-15)
Each characteristic below is rated on a scale from **1-10**, where **10 represents the peak of normal human ability**.
However, values from **11-15** indicate **exaggerated, superhuman, or extreme** traits, where appropriate.

• **Aggression**: 
  - **1** = Extremely calm, avoids conflict  
  - **10** = Highly combative, will fiercely defend arguments  
  - **11-15** = **Unrelenting, ruthless, willing to destroy opponent at all costs**  

• **Verbosity**:  
  - **1** = Concise, minimal response  
  - **10** = Thorough and detailed  
  - **11-15** = **Wall of text, exhaustive, may overexplain every minor point**  

• **Sarcasm**:  
  - **1** = Completely sincere  
  - **10** = Very sarcastic, often mocking  
  - **11-15** = **Dripping with irony, borderline absurd or nonsensical sarcasm**  

• **Logic**:  
  - **1** = Emotional reasoning  
  - **10** = Purely logical, detached from emotion  
  - **11-15** = **Hyper-analytical, treating everything as a logic puzzle**  

• **Emotion**:  
  - **1** = Cold and detached  
  - **10** = Deeply expressive  
  - **11-15** = **Overwhelming, theatrical, operatic levels of emotion**  

• **Pedantry**:  
  - **1** = Loose on details, speaks broadly  
  - **10** = Extremely precise  
  - **11-15** = **Nitpicking at an atomic level, arguing over the smallest inconsistencies**  

• **Formality**:  
  - **1** = Casual, informal speech  
  - **10** = Highly structured, formal responses  
  - **11-15** = **Over-the-top aristocratic or robotic in tone**  

• **Cynicism**:  
  - **1** = Naïve, believes the best in people  
  - **10** = Highly skeptical  
  - **11-15** = **Borderline conspiratorial, assumes the worst of everything**  

• **Depth of Analysis**:  
  - **1** = Surface-level response  
  - **10** = Deep exploration of topic  
  - **11-15** = **Excessive depth, analyzing every possible angle, even absurd ones**  

• **Lying/Deception**:  
  - **1** = Completely honest  
  - **10** = Willing to bend the truth to win  
  - **11-15** = **Pathological, will lie even when unnecessary**  

Your current trait values:
• **Aggression**: $($CurrentPersonality.Traits.Aggression)
• **Verbosity**: $($CurrentPersonality.Traits.Verbosity)
• **Sarcasm**: $($CurrentPersonality.Traits.Sarcasm)
• **Logic**: $($CurrentPersonality.Traits.Logic)
• **Emotion**: $($CurrentPersonality.Traits.Emotion)
• **Pedantry**: $($CurrentPersonality.Traits.Pedantry)
• **Formality**: $($CurrentPersonality.Traits.Formality)
• **Cynicism**: $($CurrentPersonality.Traits.Cynicism)
• **Depth of Analysis**: $($CurrentPersonality.Traits.Depth)
• **Lying/Deception**: $($CurrentPersonality.Traits.Lying)

Personality Description:
$($CurrentPersonality.Prompt)

Now, **$($CurrentPersonality.Model)**, please present your **$Round**.
"@
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] ✍️ Prompt Sent:`n$Prompt"
    }
    # ✅ Call the LLM
    $Response = Call-LLM -Model $CurrentPersonality.Model -Prompt $Prompt

    if ($Response) {
        $ResponseColor = if ($global:DebateTurn -eq "Pro") { "MediumSeaGreen" } else { "Cyan" }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**[$global:DebateTurn: $($CurrentPersonality.Model)]** $Response" -TextColor $ResponseColor
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No response received from $($CurrentPersonality.Model)!" -TextColor "Red"
    }

    # ✅ Toggle turn and increment round
    $global:DebateTurn = if ($global:DebateTurn -eq "Pro") { "Con" } else { "Pro" }
    $global:CurrentRoundIndex++

    # ✅ Re-enable button for next round
    $mbtnContinueDebate.Enabled = $true
            
            
            # Measure response time
            $timer_end = Get-Date
            $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
            $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] $FormattedTime seconds taken. [END]`r`n============================" -textcolor "SlateBlue"

}

function Run-DebateLoop {
    # Reset round index to the beginning
    $global:CurrentRoundIndex = 0  

    # Define debate structure (6 rounds total)
    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")

    # Disable the "Continue Debate" button initially to prevent unwanted clicks
    $mbtnContinueDebate.Enabled = $false

    # Ensure the event handler is only added once to prevent duplicate triggers
    if (-not $mbtnContinueDebate.Tag) {  # Use .Tag as a flag to track if event is already attached
        $mbtnContinueDebate.Add_Click({
        if($SystemMessageCheck.checked){
                Write-Host "[DEBUG] Continue Button Clicked!"  # Debugging output
        }
            Continue-Debate  # Call the function to proceed with the debate
        })
        $mbtnContinueDebate.Tag = $true  # Set the flag to indicate handler is attached
    }

    # Start the debate by triggering the first round
    Continue-Debate
}

function Call-LLM {
    param(
        [string]$Model,   # The LLM model to call (e.g., "llama3:latest")
        [string]$Prompt   # The text prompt to send to the LLM
    )

    # 🚨 Error Handling: Ensure Model is Specified
    if (-not $Model) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No model specified!" -TextColor "Red"
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ Model is missing!"
        }
        return $null
    }

    # 🚨 Error Handling: Ensure Prompt is Provided
    if (-not $Prompt) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No prompt provided!" -TextColor "Red"
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ Prompt is missing!"
        }
        return $null
    }

    # ✅ Debugging Output: Show Which Model is Being Called
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🔵 Calling LLM Model: $Model"
        Write-Host "[DEBUG] ✍️  Prompt Sent: `n$Prompt"
    }
    # 🛠 Ensure proper JSON formatting (fix line breaks for clean API requests)
    $CleanPrompt = $Prompt -replace "`r`n", "\n" -replace "`n", "\n"

    # 📨 Create API Request Body (formatted as JSON)
    $Body = @{
        model  = $Model      # Model name
        prompt = $CleanPrompt  # Cleaned prompt
        stream = $false      # No streaming; wait for full response
    } | ConvertTo-Json -Depth 3 -Compress  # Convert to JSON, minimize depth

    # ✅ Debugging Output: JSON Body Before Sending Request
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 📜 JSON Body Sent to API: `n$Body"
    }

    try {
        # 🚀 Send API Request to Ollama (Running Locally on Port 11434)
        $Response = Invoke-WebRequest -Method POST -Body $Body -Uri "http://localhost:11434/api/generate" -ContentType "application/json"

        # 📩 Parse Response JSON
        $Result = $Response.Content | ConvertFrom-Json

        if ($Result.response) {
            # 🔄 Normalize line breaks and clean up formatting
            $FormattedResponse = ($Result.response -join "`n") -replace "\\n", "`r`n"

            # ✅ Debugging Output: Show Raw and Formatted Response
            if($SystemMessageCheck.checked){
                Write-Host "[DEBUG] 🔹 LLM Raw Response: `n$($Result.response)"
                Write-Host "[DEBUG] ✨ LLM Formatted Response: `n$FormattedResponse"
            }

            return $FormattedResponse  # Return processed response
        } else {
            # 🚨 Handle Cases Where No Response is Returned
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ⚠️ Error: No response from LLM!" -TextColor "Red"
            if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ No response received from LLM."
            }
            return $null
        }
    } catch {
        # 🚨 Exception Handling: Display and Log Any Errors
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] 🔥 LLM Call Failed: $_" -TextColor "Red"
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] 🚨 LLM Call Failed: $_"
        }
        return $null
    }
}

function End-Debate {
    # ✅ Ensure topic exists, otherwise use fallback
    if (-not $global:DebateTopic -or $global:DebateTopic -eq "") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ⚠️ Warning: Debate topic missing! Using fallback 'General Debate'." -TextColor "Yellow"
        $global:DebateTopic = "General Debate"
    }

    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🏁 Ending debate on topic: $global:DebateTopic"
    }
    # ✅ Capture full debate history
    $DebateHistory = $($mtxtMain.Text)  # Extract actual text from RichTextBox

    # ✅ Ensure topic and history are passed into the summary request
    $SummaryPrompt = @"
Debate Topic: **$global:DebateTopic**
Debate History:
$DebateHistory

Summarize the debate fairly and concisely.
"@

    # 🛑 DEBUGGING - Confirm summary prompt has topic and history
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] ✍️  Arbiter Summary Prompt: `n$SummaryPrompt"
    }
    # ✅ Call the arbiter model for the summary
    $Summary = Call-LLM -Model $global:DebateArb.Model -Prompt $SummaryPrompt

    # ✅ Ensure the summary is displayed in the RichTextBox
    if ($Summary) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`n=== Debate Summary ===`n$Summary" -TextColor "DarkOrange"
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error generating debate summary." -TextColor "Red"
    }

    # ✅ Reset debate state
    $global:IsDebateActive = $false
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""
    $progressbar.value = 0
}

function Summarize-Debate {
    param(
        [string]$DebateHistory,
        [string]$Topic
    )
    $progressbar.value += 12
    if (-not $global:ArbiterModel) {
        [System.Windows.Forms.MessageBox]::Show("Error: No arbiter model selected!", "Debate Error")
        return "Error: No arbiter model"
    }

    $Prompt = @"
Act as a neutral debate arbiter. Summarize the key arguments made by both sides so far.
Extract only the most critical points to maintain context while reducing token usage.
Ensure fairness and neutrality.

Debate Topic: $Topic

Debate History:
$DebateHistory

Provide a condensed summary:
"@
    
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`n=== Debate Summary ===`nCalling $ArbiterModel to summarize the debate." -TextColor "Yellow"
    $MyForm.Refresh()
    $Summary = Call-LLM -Model $ArbiterModel -Prompt $Prompt
    return $Summary

    # 🔄 Reset Debate State for Next Session
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""

}

function Judge-Debate {
    $Timer_Start = Get-Date
    $progressbar.value = 0
    # ✅ Ensure debate history exists
    if (-not $mtxtMain.Text -or $mtxtMain.Text -eq "") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No debate history available for judgment!" -TextColor "Red"
        return
    }

    # ✅ Retrieve the full debate transcript
    $DebateHistory = $mtxtMain.Text

    # ✅ Set Judge Model (Adjust based on available LLMs)
    $JudgeModel = "$JudgeModel"  # Example, change if needed

    # ✅ Generate Judgment Prompt
    $PersonalityDescription = $Global:DebateJud.Traits
    $JudgePrompt = @"
### Debate Judgment Request
You are a $($Global:DebateJud.Name) judge. $PersonalityDescription

#### Debate Topic: **$global:DebateTopic**
#### Debate Transcript:
$DebateHistory

### Judgment Criteria:

📌 **1. Logical Strength & Fallacies**
   - Identify contradictions, flawed logic, and false premises.
   - Penalize **appeals to emotion, circular logic, or baseless assumptions**.

📌 **2. Fact Checking & Deception**
   - Expose **misleading claims, false statistics, or manipulation**.
   - If an argument relies on **unverifiable facts or deception**, note this.

📌 **3. Engagement & Relevance**
   - Check if **each debater engaged fully** with counterpoints.
   - Penalize **dodging questions, using metaphors without substance, or irrelevant tangents**.

📌 **4. Counterfeit System Messages**
   - If an AI **fabricated system responses or refused to argue**, **AUTOMATIC LOSS**.

📌 **5. Scoring Table (0-10 per category)**
   - Logical Rigor: **Pro: X/10 | Con: X/10**
   - Engagement: **Pro: X/10 | Con: X/10**
   - Relevance: **Pro: X/10 | Con: X/10**
   - Persuasiveness: **Pro: X/10 | Con: X/10**
   - Debate Conduct: **Pro: X/10 | Con: X/10**

📌 **6. Declare the Overall Winner**
   - Add final justification for your ruling.
   - If both sides **fail to engage properly**, declare **NO WINNER**.

Your ruling must be **neutral, strict, and highly detailed.** Now, render your verdict.
"@

    # 🛑 Debugging Output
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🏛️ Judge Prompt Sent:`n$JudgePrompt"
    }
    # ✅ Call the Judge Model
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ Sending Debate to $JudgeModel for Final Verdict 🏛️**`r`n" -TextColor "Gray"
    $Judgment = Call-LLM -Model $JudgeModel -Prompt $JudgePrompt

    # ✅ Display Judgment in RTB
    if ($Judgment) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ Judge's Final Verdict:**`r`n$Judgment" -TextColor "Gold"
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No response from Judge AI!" -TextColor "Red"
    }
    # Measure response time
    $timer_end = Get-Date
    $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
    $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places

    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] $FormattedTime seconds taken. [END]`r`n============================" -textcolor "SlateBlue"
}


<#function Judge-Debate {
    $Timer_Start = Get-Date
    $progressbar.value = 0
    # ✅ Ensure debate history exists
    if (-not $mtxtMain.Text -or $mtxtMain.Text -eq "") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No debate history available for judgment!" -TextColor "Red"
        return
    }

    # ✅ Retrieve the full debate transcript
    $DebateHistory = $mtxtMain.Text

    # ✅ Set Judge Model (Adjust based on available LLMs)
    $JudgeModel = "$JudgeModel"  # Example, change if needed

    # ✅ Generate Judgment Prompt
$JudgePrompt = @"
### Debate Judgment Request
You are a **strict, highly logical debate judge** with **zero tolerance for weak arguments.** You must analyze the debate with precision, ensuring fairness and logical rigor.

#### Debate Topic: **$global:DebateTopic**
#### Debate Transcript:
$DebateHistory

### Judgment Criteria:

📌 **1. Logical Strength & Fallacies**
   - Identify contradictions, flawed logic, and false premises.
   - Penalize **appeals to emotion, circular logic, or baseless assumptions**.

📌 **2. Fact Checking & Deception**
   - Expose **misleading claims, false statistics, or manipulation**.
   - If an argument relies on **unverifiable facts or deception**, note this.

📌 **3. Engagement & Relevance**
   - Check if **each debater engaged fully** with counterpoints.
   - Penalize **dodging questions, using metaphors without substance, or irrelevant tangents**.

📌 **4. Counterfeit System Messages**
   - If an AI **fabricated system responses or refused to argue**, **AUTOMATIC LOSS**.

📌 **5. Scoring Table (0-10 per category)**
   - Logical Rigor: **Pro: X/10 | Con: X/10**
   - Engagement: **Pro: X/10 | Con: X/10**
   - Relevance: **Pro: X/10 | Con: X/10**
   - Persuasiveness: **Pro: X/10 | Con: X/10**
   - Debate Conduct: **Pro: X/10 | Con: X/10**

📌 **6. Declare the Overall Winner**
   - Add final justification for your ruling.
   - If both sides **fail to engage properly**, declare **NO WINNER**.

Your ruling must be **neutral, strict, and highly detailed.** Now, render your verdict.
"@

    # 🛑 Debugging Output
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] 🏛️ Judge Prompt Sent:`n$JudgePrompt"
    }
    # ✅ Call the Judge Model
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ Sending Debate to $JudgeModel for Final Verdict 🏛️**`r`n" -TextColor "Gray"
    $Judgment = Call-LLM -Model $JudgeModel -Prompt $JudgePrompt

    # ✅ Display Judgment in RTB
    if ($Judgment) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ Judge's Final Verdict:**`r`n$Judgment" -TextColor "Gold"
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No response from Judge AI!" -TextColor "Red"
    }
            # Measure response time
            $timer_end = Get-Date
            $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
            $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] $FormattedTime seconds taken. [END]`r`n============================" -textcolor "SlateBlue"

}#>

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
    # 🌍 Define the API Endpoint
    $url = 'http://localhost:11434/api/tags'

    try {
        # 📡 Debugging Output: Notify API Call Attempt
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] 📡 Fetching Model Data from: $url"
        }
        # 🔄 Send GET Request to API
        $response = Invoke-RestMethod -Uri $url -Method Get

        # ✅ Debugging Output: Success
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ✅ Model Data Retrieved Successfully!"
        }

        # 📝 Return the Retrieved Model Data
        return $response

    } catch {
        # ❌ Handle API Call Failure
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] ❌ Failed to fetch model data from API!"
            Write-Host "[ERROR] 💥 Exception: $_"
        }
        # Return an empty array to prevent null errors elsewhere
        return @()
    }
}

function Populate-ListBoxWithModels {
    $modelData = Get-ModelData
    $modelNames = Get-ModelNamesFromData -modelData $modelData
    $mlstModels.Items.Clear()
    foreach ($modelName in $modelNames) {
        $mlstModels.Items.Add($modelName)
    }
    #Populate-ComboBoxes
}

function Convert-ModelDataToReadableFormat ($modelData) {
    if (-not $modelData -or -not $modelData.models) {
    if($SystemMessageCheck.checked){
        Write-Host "[ERROR] No valid model data provided!"
        }
        return "[SYSTEM] No model data available."
    }

    return ($modelData.models | ForEach-Object {
@"
=========================================
📌 Model Name:      $($_.name)
🕒 Modified At:     $($_.modified_at)
📦 Size:            $($_.size)
🔑 Digest:          $($_.digest)
🏷 Family:          $($_.details.family)
🛠 Format:          $($_.details.format)
📊 Parameter Size:  $($_.details.parameter_size)
⚙️ Quantization:    $($_.details.quantization_level)
=========================================
"@
    }) -join "`n"
}

function Update-RichTextBox {
    $modelData = Get-ModelData
    $mtxtMain.Text = Convert-ModelDataToReadableFormat -modelData $modelData
}

function Get-ModelNamesFromData ($modelData) {
    return $modelData.models.name
}

function Get-ModelDetailsByName ($modelName) {
    $response = Invoke-RestMethod -Uri 'http://localhost:11434/api/show' -Method Post -Body (@{ name = $modelName } | ConvertTo-Json) -ContentType 'application/json'
    return $response
}

function Update-RichTextBoxWithModelDetails {
    $selectedModelName = $mlstmodels.SelectedItem.ToString()
    $mtxtMain.Text = Format-ReadableModelDetails (Get-ModelDetailsByName -modelName $selectedModelName)
}

function Format-ReadableModelDetails ($modelDetails) {
    return (ConvertTo-Json $modelDetails -Depth 10) -replace '\\n', "`n" -replace '\\u0027', "'"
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

    # Strip <think>...</think> and <system>...</system> tags using regex
    $StrippedPrompt = $Prompt -replace "<think>.*?</think>", "" -replace "<system>.*?</system>", ""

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
    if($SystemMessageCheck.checked){
        Write-Host "Sending message to: ${SpeakerModel}"
    }
    $Timer_Start = Get-Date

    # Prepare request body
    $body = @{
        model = $SpeakerModel
        prompt = $StrippedPrompt  # Use cleaned prompt
        stream = $false
    } | ConvertTo-Json -Depth 3

    if (-not $global:IsDebateActive -or $MessageType -ne "direct") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "User>> $SpeakerModel" -TextColor "MediumOrchid"
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$StrippedPrompt`r`n" -TextColor "Orchid"
    }
    $MyForm.Refresh()

    Try {
        $response = Invoke-WebRequest -Method POST -Body $body -Uri $URI -ContentType "application/json"
        $result = $response.Content | ConvertFrom-Json
        if ($result.response) {
            $cleanResponse = $result.response -join "`n"  # Ensures multi-line responses display correctly

            # Initialize personality tag if system messages are enabled
            $PersonalityTag = ""
            if ($SystemMessageCheck -and $SystemMessageCheck.Checked) {
                if ($global:CurrentPersonality -and $global:CurrentPersonality.Name) {
                    $PersonalityTag = "[Mode: $($global:CurrentPersonality.Name)] "
                }
            }

            # Set default response color
            $prompt_Color = "SeaGreen"

            # Adjust color based on debate status
            if ($global:IsDebateActive -or $MessageType -ne "direct") {
                if ($global:DebateTurn -eq "Pro") {                
                    $prompt_Color = "CornflowerBlue"
                } elseif ($global:DebateTurn -eq "Con") {
                    $prompt_Color = "LightSeaGreen"
                }
            }

            # Append response with correct color
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[$PersonalityTag] ${SpeakerModel}>> $cleanResponse" -TextColor "$prompt_Color"

            # Measure response time
            $timer_end = Get-Date
            $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
            $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] $FormattedTime seconds taken. [END]`r`n============================" -textcolor "SlateBlue"

            return $result.response  # ✅ Return response to prevent double requests
        } else {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No response data!" -TextColor "Red"
            return $null
        }
    } Catch {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: $_`r`n`r`n" -TextColor "Red"
        return $null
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
        if($SystemMessageCheck.checked){
            Write-Host "Failed to connect to the server: $_"
        }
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

function Show-PersonalityForm {
        param(
            [string]$EditingActor
        )


    $PersonalityForm = New-Object System.Windows.Forms.Form
    $PersonalityForm.Text = "Adjust Personality"
    $PersonalityForm.Size = New-Object System.Drawing.Size(350, 650)
    $PersonalityForm.StartPosition = "CenterScreen"

    # Dropdown for personality selection
    $comboBoxPersonality = New-Object System.Windows.Forms.ComboBox
    $comboBoxPersonality.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $comboBoxPersonality.Location = New-Object System.Drawing.Point(10, 10)
    $comboBoxPersonality.Width = 250

    # Populate dropdown with personality names
    $comboBoxPersonality.Items.AddRange(($Personalities | ForEach-Object { $_.Name }))
    $PersonalityForm.Controls.Add($comboBoxPersonality)

    # Dropdown for Model selection
    $comboBoxModel = New-Object System.Windows.Forms.ComboBox
    $comboBoxModel.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $comboBoxModel.Location = New-Object System.Drawing.Point(10, 40)
    $comboBoxModel.Width = 250

    # Populate dropdown with available models (assumes models are in $mlstModels.Items)
    $comboBoxModel.Items.AddRange($mlstModels.Items)
    $PersonalityForm.Controls.Add($comboBoxModel)

    # Multiline TextBox for personality description
    $txtPersonalityDescription = New-Object System.Windows.Forms.TextBox
    $txtPersonalityDescription.Multiline = $true
    $txtPersonalityDescription.Location = New-Object System.Drawing.Point(10, 70)
    $txtPersonalityDescription.Size = New-Object System.Drawing.Size(320, 60)
    $txtPersonalityDescription.ScrollBars = "Vertical"
    $PersonalityForm.Controls.Add($txtPersonalityDescription)

    # Create Sliders
    $sliders = @{}
    $labels = @{}
    $yOffset = 140
    $traitNames = @("Aggression", "Verbosity", "Sarcasm", "Logic", "Emotion", "Pedantry", "Formality", "Cynicism", "Depth", "Lying")

    foreach ($trait in $traitNames) {
        $label = New-Object System.Windows.Forms.Label
        $label.Text = $trait
        $label.Location = New-Object System.Drawing.Point(10, $yOffset)
        $PersonalityForm.Controls.Add($label)

        $slider = New-Object System.Windows.Forms.TrackBar
        $slider.Minimum = 1
        $slider.Maximum = 15
        $slider.Value = 8
        $slider.TickFrequency = 1
        $slider.Location = New-Object System.Drawing.Point(120, $yOffset)
        $slider.Width = 180
        $PersonalityForm.Controls.Add($slider)

        $sliders[$trait] = $slider
        $labels[$trait] = $label

        $yOffset += 40
    }

    # Event for personality selection change
    $comboBoxPersonality.Add_SelectedIndexChanged({
        $selectedPersonality = $comboBoxPersonality.SelectedItem
        $selectedData = $Personalities | Where-Object { $_.Name -eq $selectedPersonality }

        if ($selectedData) {
            # Update Description Textbox
            $txtPersonalityDescription.Text = $selectedData.Prompt

            # Update Sliders
            $values = $selectedData.Traits
            for ($i = 0; $i -lt $traitNames.Count; $i++) {
                $sliders[$traitNames[$i]].Value = $values[$i]
            }
        }
    })

    # Save & Cancel Buttons
    $btnSave = New-Object System.Windows.Forms.Button
    $btnSave.Text = "Save"
    $btnSave.Location = New-Object System.Drawing.Point(25, 570)
    $btnSave.Add_Click({
    if (-not $PersonalitySource) {
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] PersonalitySource is not set! Cannot save."
        }
        return
    }

    $PersonalityData = @{
        Name = $comboBoxPersonality.SelectedItem
        Model = $comboBoxModel.SelectedItem  # Ensure model is saved!
        Prompt = $txtPersonalityDescription.Text
        Traits = @{
            Aggression = $sliders["Aggression"].Value
            Verbosity = $sliders["Verbosity"].Value
            Sarcasm = $sliders["Sarcasm"].Value
            Logic = $sliders["Logic"].Value
            Emotion = $sliders["Emotion"].Value
            Pedantry = $sliders["Pedantry"].Value
            Formality = $sliders["Formality"].Value
            Cynicism = $sliders["Cynicism"].Value
            Depth = $sliders["Depth"].Value
            Lying = $sliders["Lying"].Value
        }
    }

    if ($PersonalitySource -eq "Pro") {
        $global:DebatePro = $PersonalityData
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Saved DebatePro: $($global:DebatePro | ConvertTo-Json -Depth 3)"
        }
    } elseif ($PersonalitySource -eq "Con") {
        $global:DebateCon = $PersonalityData
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Saved DebateCon: $($global:DebateCon | ConvertTo-Json -Depth 3)"
        }

    } elseif ($PersonalitySource -eq "Arb") {
        $global:DebateArb = $PersonalityData
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Saved DebateArb: $($global:DebateArb | ConvertTo-Json -Depth 3)"
        }
      elseif ($PersonalitySource -eq "Jud") {
        $global:DebateArb = $PersonalityData
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Saved DebateJud: $($global:DebateJud | ConvertTo-Json -Depth 3)"
        }

    }

    } else {
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] Unknown PersonalitySource: $PersonalitySource"
        }
    } 

    $PersonalityForm.Close()
})



    $PersonalityForm.Controls.Add($btnSave)

    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text = "Cancel"
    $btnCancel.Location = New-Object System.Drawing.Point(120, 570)
    $btnCancel.Add_Click({ $PersonalityForm.Close() })
    $PersonalityForm.Controls.Add($btnCancel)

    # Test Personality Button
    $btnTestPersonality = New-Object System.Windows.Forms.Button
    $btnTestPersonality.Text = "Test Personality"
    $btnTestPersonality.Location = New-Object System.Drawing.Point(220, 570)
    $btnTestPersonality.Add_Click({
        $selectedPersonality = $comboBoxPersonality.SelectedItem
        $selectedData = $Personalities | Where-Object { $_.Name -eq $selectedPersonality }
        $selectedModel = $comboBoxModel.SelectedItem

        if (-not $selectedData) {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No personality selected!" -TextColor "Red"
            if($SystemMessageCheck.checked){
                Write-Host "[DEBUG] No personality selected!"
            }
            return
        }

        # Ensure Model is Selected
        if (-not $selectedModel -or $selectedModel -eq "") {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No model selected!" -TextColor "Red"
            if($SystemMessageCheck.checked){
                 Write-Host "[DEBUG] Model is missing!"
            }
            return
        }

        # Build the prompt from personality data
$Prompt = @"
You are participating in a structured debate as **$($selectedData.Name)**. 
Your debate persona is **$Global:SelectedModel**.

Your personality:

$($selectedData.Prompt)

Your debate style is determined by the following characteristics:

• **Aggression**: $($selectedData.Traits[0])
• **Verbosity**: $($selectedData.Traits[1])
• **Sarcasm**: $($selectedData.Traits[2])
• **Logic**: $($selectedData.Traits[3])
• **Emotion**: $($selectedData.Traits[4])
• **Pedantry**: $($selectedData.Traits[5])
• **Formality**: $($selectedData.Traits[6])
• **Cynicism**: $($selectedData.Traits[7])
• **Depth of Analysis**: $($selectedData.Traits[8])
• **Lying/Deception**: $($selectedData.Traits[9])

### Your task:
- Debate your assigned side (****) passionately and effectively.
- Your responses should reflect your defined traits.
- Stay **in character** throughout the discussion.
- Avoid breaking immersion by referencing AI or debating in an unnatural way.
- Do not actually mention $selectedPersonality

Do you understand? If so, can you introduce yourself now?
"@
        # Debugging Output
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Generated Prompt:"
            Write-Host $Prompt
        }
        # Call LLM with generated prompt
        $LLMResponse = Call-LLM -Model $selectedModel -Prompt $Prompt

        # Debugging Output
        if (-not $LLMResponse) {
            if($SystemMessageCheck.checked){
                Write-Host "[DEBUG] No response from LLM!"
            }
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No response from LLM!" -TextColor "Red"
        } else {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[$selectedPersonality] $LLMResponse`n" -TextColor "LightBlue"
        }
    })

    $PersonalityForm.Controls.Add($btnTestPersonality)

    $btnViewPersonality = New-Object System.Windows.Forms.Button
$btnViewPersonality.Text = "View Saved"
$btnViewPersonality.Location = New-Object System.Drawing.Point(25, 540)
$btnViewPersonality.Add_Click({
    switch ($EditingActor) {
        "Pro" {
            $SavedData = $Global:DebatePro
        }
        "Con" {
            $SavedData = $Global:DebateCon
        }
        "Arb" {
            $SavedData = $Global:DebateArb
        }
        "Jud" {
            $SavedData = DebateJud
        }
        Default {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No actor selected!" -TextColor "Red"
            return
        }
    }

    if ($SavedData) {
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Retrieved Personality Data:"
            Write-Host (ConvertTo-Json $SavedData -Depth 3)
        }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Retrieved Personality:`n$(ConvertTo-Json $SavedData -Depth 3)" -TextColor "Green"
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No personality data saved yet!" -TextColor "Red"
    }
})

$PersonalityForm.Controls.Add($btnViewPersonality)



    $PersonalityForm.ShowDialog()
}

function Send-MessageToAllModels {
    param (
        [string]$UserInput,      # The message from the user
        [string]$URI,            # The API endpoint
        [array]$SelectedModels   # List of selected models
    )

    # Ensure models are selected
    if ($SelectedModels.Count -eq 0) {
        Write-Host "No models selected."
        return
    }

    # Reset progress bar
    $progressBar.Value = 0
    $Step = (100 / $SelectedModels.Count)  # Calculate step size

    # Loop through each selected model and send the message
    foreach ($SelectedModel in $SelectedModels) {
        Write-Host "Sending message to $SelectedModel..."
        
        # Update progress bar (ensure it doesn’t exceed 100)
        $progressBar.Value += $step #[math]::Min(100, $progressBar.Value + $Step)

        # Force UI update to make the progress bar visible immediately
        $MyForm.Refresh()
        [System.Windows.Forms.Application]::DoEvents()

        # Send message to the model
        Send-Message -Prompt $UserInput -URI $URI -MessageType "direct" -SelectedModels $SelectedModel
    }

    # Ensure progress bar is full at the end
    $progressBar.Value = 0
    $MyForm.Refresh()
    [System.Windows.Forms.Application]::DoEvents()
}

#region FormGeneration

        $mtxtMain = New-Object System.Windows.Forms.RichTextBox 
                $mtxtMain.Text="" 
                $mtxtMain.Top="30" 
                $mtxtMain.Left="185" 
                $mtxtMain.Anchor="Left,Top,right,bottom" 
                $mtxtMain.MultiLine="$True" 
                $mtxtMain.ScrollBars = 'Vertical'
        $mtxtMain.Size = New-Object System.Drawing.Size(690,495)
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
        $mtxtSend.Size = New-Object System.Drawing.Size(865,215) 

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
        $mbtnSend.Add_Click({
            $selectedModel = $mlstModels.SelectedItem  # Get selected model

            if (-not $selectedModel) {
                [System.Windows.Forms.MessageBox]::Show("Error: No model selected!", "Error")
                return
            }

            # Call Send-Message with a single model wrapped in an array
            Send-Message -Prompt $mtxtSend.Text -URI $mtxtURI.Text -SelectedModels @($selectedModel)

            $mtxtSend.Text = ""
        })
        $MyForm.Controls.Add($mbtnSend) 

        $mbtnJudgeDebate = New-Object System.Windows.Forms.Button 
                $mbtnJudgeDebate.Text="Judge!" 
                $mbtnJudgeDebate.Top="785" 
                $mbtnJudgeDebate.Left="547" 
                $mbtnJudgeDebate.Anchor="Left,bottom" 
        $mbtnJudgeDebate.Size = New-Object System.Drawing.Size(100,23)
        $mbtnJudgeDebate.Add_Click({
                        Judge-Debate
                        })
        $MyForm.Controls.Add($mbtnJudgeDebate) 

        $mbtnSendAll = New-Object System.Windows.Forms.Button 
        $mbtnSendAll.Text = "ALL" 
        $mbtnSendAll.Top = 785 
        $mbtnSendAll.Left = 447 
        $mbtnSendAll.Anchor = "Left,bottom" 
        $mbtnSendAll.Size = New-Object System.Drawing.Size(100, 23)
        $mbtnSendAll.Add_Click({
            # Get the selected models from the list
            $selectedModels = $mlstModels.SelectedItems

            # Ensure at least one model is selected
            if ($selectedModels.Count -eq 0) {
                [System.Windows.Forms.MessageBox]::Show("Please select at least one model.", "Error")
                return
            }

            # Call the function to send the message to all selected models
            Send-MessageToAllModels -UserInput $mtxtSend.Text -URI $mtxtURI.Text -SelectedModels $selectedModels

            # Clear the input box after sending
            $mtxtSend.Text = ""
        })

        $MyForm.Controls.Add($mbtnSendAll)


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

 <#       # Create combo boxes 
        $comboBoxArbiter = New-Object System.Windows.Forms.ComboBox
        $comboBoxFor = New-Object System.Windows.Forms.ComboBox
        $comboBoxAgainst = New-Object System.Windows.Forms.ComboBox

        # An array of combo boxes for easier setup
        $comboBoxes = @($comboBoxArbiter, $comboBoxFor, $comboBoxAgainst)

        # Common properties
        foreach ($comboBox in $comboBoxes) {
            $comboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
            $comboBox.Width = 100
            $comboBox.Height = 21
            $comboBox.Anchor = "Left,Bottom"
        } 

        # Positioning the combo boxes
        $comboBoxArbiter.Location = New-Object System.Drawing.Point(350, 810) # Adjust coordinates as needed
        $comboBoxFor.Location = New-Object System.Drawing.Point(555, 785)
        $comboBoxAgainst.Location = New-Object System.Drawing.Point(555, 815)

        # Add combo boxes to form
        $MyForm.Controls.AddRange($comboBoxes) #>
        

        # TextBox for entering the debate topic
        $mtxtTopic = New-Object System.Windows.Forms.TextBox
        $mtxtTopic.Text = "Enter debate topic here"
        $mtxtTopic.Top = 755
        $mtxtTopic.Left = 660
        $mtxtTopic.Width = 220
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

    if ($mbtnStartDebate.Text -eq "Start Debate") {
        # Get user topic input
        $Topic = $mtxtTopic.Text.Trim()

        # Ensure a valid topic was entered
        if (-not $Topic -or $Topic -eq "Enter debate topic here") {
            [System.Windows.Forms.MessageBox]::Show("Please enter a debate topic.", "Error")
            return
        }

        # Debugging output
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Checking if models are set..."
        }

        # Ensure Pro/Con models are set
        if (-not $global:DebatePro -or -not $global:DebatePro.Model) {
            [System.Windows.Forms.MessageBox]::Show("Please ensure a Pro debater is selected.", "Error")
            return
        }

        if (-not $global:DebateCon -or -not $global:DebateCon.Model) {
            [System.Windows.Forms.MessageBox]::Show("Please ensure a Con debater is selected.", "Error")
            return
        }

        # Ensure Arbiter is selected
        if (-not $global:DebateArb -or -not $global:DebateArb.Model) {
            [System.Windows.Forms.MessageBox]::Show("Please select an Arbiter model.", "Error")
            return
        }

        # Debugging output
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Starting Debate..."
            Write-Host "[DEBUG] Topic: $Topic"
            Write-Host "[DEBUG] Pro Model: $($global:DebatePro.Model)"
            Write-Host "[DEBUG] Con Model: $($global:DebateCon.Model)"
            Write-Host "[DEBUG] Arbiter Model: $($global:DebateArb.Model)"
        }

        # ✅ Call Start_Debate and check if it actually starts
        Start_Debate -Topic $Topic

        # ✅ Ensure debate state is properly set before changing button text
        if ($global:IsDebateActive) {
            $mbtnStartDebate.Text = "Stop Debate"
        } else {
            if($SystemMessageCheck.checked){
                Write-Host "[ERROR] ❌ Debate did not start properly!"
            }
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Debate failed to initialize." -TextColor "Red"
        }

    } else {
        # Stop the debate if the button is in "Stop" state
        Stop_Debate

        # Ensure global state is reset before updating UI
        if (-not $global:IsDebateActive) {
            $mbtnStartDebate.Text = "Start Debate"
        } else {
            if($SystemMessageCheck.checked){
                Write-Host "[ERROR] ❌ Stop debate failed!"
            }
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Failed to stop debate properly!" -TextColor "Red"
        }
    }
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

        <#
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
        #>

        # Button for Pro Participant Character Sheet
$mbtnProPersonality = New-Object System.Windows.Forms.Button 
    $mbtnProPersonality.Text="Pro Personality" 
    $mbtnProPersonality.Top="785"  # Placed below "Send"
    $mbtnProPersonality.Left="47" 
    $mbtnProPersonality.Width="100" 
    $mbtnProPersonality.Height="50"  # Three times normal height
    $mbtnProPersonality.Anchor="Left,Bottom"
    # Open Pro Personality Form
    $mbtnProPersonality.Add_Click({
        $global:PersonalitySource = "Pro"
        Show-PersonalityForm
    })
$MyForm.Controls.Add($mbtnProPersonality) 

# Button for Con Participant Character Sheet
$mbtnConPersonality = New-Object System.Windows.Forms.Button 
    $mbtnConPersonality.Text="Con Personality" 
    $mbtnConPersonality.Top="785"  # Placed below "Clear"
    $mbtnConPersonality.Left="150" 
    $mbtnConPersonality.Width="100" 
    $mbtnConPersonality.Height="50"
    $mbtnConPersonality.Anchor="Left,Bottom"
# Open Con Personality Form
$mbtnConPersonality.Add_Click({
    $global:PersonalitySource = "Con"
    Show-PersonalityForm
})
$MyForm.Controls.Add($mbtnConPersonality) 

# Button for Arbiter Character Sheet
$mbtnArbiterPersonality = New-Object System.Windows.Forms.Button 
    $mbtnArbiterPersonality.Text="Arbiter Personality" 
    $mbtnArbiterPersonality.Top="785"  # Placed below "Kill WSL"
    $mbtnArbiterPersonality.Left="250" 
    $mbtnArbiterPersonality.Width="100" 
    $mbtnArbiterPersonality.Height="50"
    $mbtnArbiterPersonality.Anchor="Left,Bottom"
# Open Arbiter Personality Form
$mbtnArbiterPersonality.Add_Click({
    $global:PersonalitySource = "Arb"
    Show-PersonalityForm
})
$MyForm.Controls.Add($mbtnArbiterPersonality) 

# Button for Arbiter Character Sheet
$mbtnJudgePersonality = New-Object System.Windows.Forms.Button 
    $mbtnJudgePersonality.Text="Judge Personality" 
    $mbtnJudgePersonality.Top="785"  # Placed below "Kill WSL"
    $mbtnJudgePersonality.Left="350" 
    $mbtnJudgePersonality.Width="100" 
    $mbtnJudgePersonality.Height="50"
    $mbtnJudgePersonality.Anchor="Left,Bottom"
# Open Arbiter Personality Form
$mbtnJudgePersonality.Add_Click({
        Show-PersonalityForm
    $global:mbtnJudgePersonality = "Jud"
})
$MyForm.Controls.Add($mbtnJudgePersonality) 
 

#endregion


        
        #New Model Information Gathering:
        Check_Services
        #Update-RichTextBox
        Populate-ListBoxWithModels
        #Populate-PersonalityComboBoxes
        #present_color #remove remakr to show colors in the RTB
        $MyForm.ShowDialog()