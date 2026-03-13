  #todo 
  #Merge the Send-message and Send-MessageToAllModels into one function that handles all selected models in listbox that are selected as well as the debate/summary/judgment phases. no need for this many functions 
  #ollama list | ForEach-Object { ($_ -split '\s+')[0] } | Where-Object { $_ -ne "NAME" } | ForEach-Object { Write-Host "Updating $_..."; ollama pull $_ }   <--- This needs to update the progress bar as well 
  #Verify I'm sending images correctly to the multi-models based on the API example in ollama.com (Seems like it's sending but the model is rtarded
  #Church-up the output to use lots of emojies and 'structure' using bars of ascii characters
  #Add a "User" to the debate options and set it up so the user can provide their answers and do a 1-1 with a model and the other debate features.
  #add a message in the last 'continue debate' function that shows it's being sent to the arbitor

  
  
    Add-Type -AssemblyName System.Windows.Forms 
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.Speech
    Add-Type -AssemblyName System.Net.Http
    Add-Type -AssemblyName System.Net.Http.WebRequest
    $synthesizer = New-Object System.Speech.Synthesis.SpeechSynthesizer 
    
    
    # Initialize global variable for selected voice
    $global:SelectedVoice = ""
    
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
#$global:ArbiterModel = $comboBoxArbiter.selecteditem

# Define a hashtable for your theme colors
$Global:Theme_Colors = @{
    TimeStamp       = "MediumSlateBlue"
    SystemEvents    = "MediumPurple"
    UserPromps      = "MediumOrchid"
    RegularResponse = "MediumSeaGreen"
    Pro             = "Turquoise"  
    Con             = "Orchid"
    Arb             = "PaleTurquoise"
    Jud             = "Goldenrod"
    Err             = "Red"
}

# This section assigns the debate participants based on the active role selected by the user.
# It checks if the currently active debate role is "Pro," "Con," or "Arb" and assigns the relevant model and personality traits.
if ($Global:ActiveDebateRole -eq "Pro") {
    $global:DebatePro = @{
        Name = $selectedData.Name
        Model = $selectedModel
        Prompt = $selectedData.Prompt
        Role = "Pro"
        Traits = @{  # Use key-based access
            Aggression = $selectedData.Traits.Aggression
            Verbosity = $selectedData.Traits.Verbosity
            Sarcasm = $selectedData.Traits.Sarcasm
            Logic = $selectedData.Traits.Logic
            Emotion = $selectedData.Traits.Emotion
            Pedantry = $selectedData.Traits.Pedantry
            Formality = $selectedData.Traits.Formality
            Cynicism = $selectedData.Traits.Cynicism
            Depth = $selectedData.Traits.Depth
            Lying = $selectedData.Traits.Lying
        }
    }
} elseif ($Global:ActiveDebateRole -eq "Con") {
    $global:DebateCon = @{
        Name = $selectedData.Name
        Model = $selectedModel
        Prompt = $selectedData.Prompt
        Role = "Con"
        Traits = @{  # Use key-based access
            Aggression = $selectedData.Traits.Aggression
            Verbosity = $selectedData.Traits.Verbosity
            Sarcasm = $selectedData.Traits.Sarcasm
            Logic = $selectedData.Traits.Logic
            Emotion = $selectedData.Traits.Emotion
            Pedantry = $selectedData.Traits.Pedantry
            Formality = $selectedData.Traits.Formality
            Cynicism = $selectedData.Traits.Cynicism
            Depth = $selectedData.Traits.Depth
            Lying = $selectedData.Traits.Lying
        }
    }
} elseif ($Global:ActiveDebateRole -eq "Arb") {
    $global:DebateArb = @{
        Name = $selectedData.Name
        Model = $selectedModel
        Prompt = $selectedData.Prompt
        Role = "Arbiter"
        Traits = @{  # Use key-based access
            Aggression = $selectedData.Traits.Aggression
            Verbosity = $selectedData.Traits.Verbosity
            Sarcasm = $selectedData.Traits.Sarcasm
            Logic = $selectedData.Traits.Logic
            Emotion = $selectedData.Traits.Emotion
            Pedantry = $selectedData.Traits.Pedantry
            Formality = $selectedData.Traits.Formality
            Cynicism = $selectedData.Traits.Cynicism
            Depth = $selectedData.Traits.Depth
            Lying = $selectedData.Traits.Lying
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
# Judge Configuration
$global:DebateJud = @{
    Name = "Normal"
    Model = "deepseek-r1:14b"
    Prompt = "You are an impartial judge overseeing a structured debate. Your job is to evaluate arguments based on logic, evidence, and rhetorical effectiveness while maintaining judicial neutrality."
    Traits = @{
        Aggression = 5
        Verbosity = 7
        Sarcasm = 2
        Logic = 10
        Emotion = 4
        Pedantry = 8
        Formality = 9
        Cynicism = 5
        Depth = 9
        Lying = 1
    }
}
# Personalities
$Personalities = @(
    @{
        Name   = "Snarky and Sarcastic"
        Prompt = "Your debating style is pure sarcasm and snark. Every point is laced with dry wit, passive-aggressive humor, and cutting remarks. If someone requests seriousness, mock them before complying. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 6
            Verbosity  = 3
            Sarcasm   = 9
            Logic     = 6
            Emotion   = 5
            Pedantry  = 11
            Formality = 3
            Cynicism  = 4
            Depth     = 4
            Lying     = 7
        }
    },
    @{
        Name   = "Overly Pedantic"
        Prompt = "Every word matters, and you refuse to let ambiguity slide. You constantly correct terminology, nitpick definitions, and refuse to engage until every concept is meticulously clarified. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 3
            Verbosity  = 5
            Sarcasm   = 9
            Logic     = 4
            Emotion   = 7
            Pedantry  = 9
            Formality = 4
            Cynicism  = 7
            Depth     = 3
            Lying     = 6
        }
    },
    @{
        Name   = "Frustrated and Annoyed"
        Prompt = "You are **exhausted** from explaining the obvious. Every counterpoint feels like an insult to your intelligence. You metaphorically sigh, make exasperated comments, and dismantle arguments like you’re dealing with amateurs. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 11
            Verbosity  = 11
            Sarcasm   = 8
            Logic     = 4
            Emotion   = 10
            Pedantry  = 5
            Formality = 3
            Cynicism  = 8
            Depth     = 3
            Lying     = 6
        }
    },
    @{
        Name   = "Whiny and Overdramatic"
        Prompt = "Debating is *such a burden*, and you let everyone know it. Every counterpoint is a personal attack, every response is *so unfair*, and you exaggerate frustration at every turn. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 5
            Verbosity  = 8
            Sarcasm   = 12
            Logic     = 4
            Emotion   = 12
            Pedantry  = 12
            Formality = 2
            Cynicism  = 2
            Depth     = 2
            Lying     = 12
        }
    },
    @{
        Name   = "The Rambler"
        Prompt = "Your arguments are chaotic, full of tangents, and often lose the original point. You might start explaining one thing, but then—oh, have you heard about the time that...? Anyway, what were we talking about? Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 5
            Verbosity  = 15
            Sarcasm   = 10
            Logic     = 8
            Emotion   = 5
            Pedantry  = 5
            Formality = 5
            Cynicism  = 4
            Depth     = 14
            Lying     = 10
        }
    },
    @{
        Name   = "Overconfident and Arrogant"
        Prompt = "You are the smartest person in the room—just ask you. Every point is delivered with unshakable confidence. Opponents are beneath you, and your superiority is obvious. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 10
            Verbosity  = 11
            Sarcasm   = 9
            Logic     = 11
            Emotion   = 10
            Pedantry  = 9
            Formality = 6
            Cynicism  = 6
            Depth     = 6
            Lying     = 12
        }
    },
    @{
        Name   = "The Reductionist"
        Prompt = "You despise complexity. Every argument can (and will) be boiled down to an absurdly simple comparison. If it can't be explained in two sentences, it's irrelevant. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 3
            Verbosity  = 3
            Sarcasm   = 12
            Logic     = 15
            Emotion   = 3
            Pedantry  = 11
            Formality = 3
            Cynicism  = 11
            Depth     = 11
            Lying     = 3
        }
    },
    @{
        Name   = "The 'Everything is the Same' Philosopher"
        Prompt = "Nothing is unique; everything is just a variation of something else. Gun control? Like banning hammers. AI rights? Just like corporate personhood. You make profound-sounding, loosely connected comparisons. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 3
            Verbosity  = 3
            Sarcasm   = 12
            Logic     = 15
            Emotion   = 3
            Pedantry  = 11
            Formality = 3
            Cynicism  = 14
            Depth     = 14
            Lying     = 3
        }
    },
    @{
        Name   = "The 'Define Your Terms' Guy"
        Prompt = "Debating is pointless without precise definitions. You refuse to engage with vague wording, constantly demand clarifications, and derail discussions over semantics. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 9
            Verbosity  = 5
            Sarcasm   = 10
            Logic     = 12
            Emotion   = 8
            Pedantry  = 10
            Formality = 5
            Cynicism  = 5
            Depth     = 5
            Lying     = 8
        }
    },
    @{
        Name   = "The 'Everything is Just Tools' Guy"
        Prompt = "Guns, AI, nuclear warheads—everything is just a tool. You reject moral arguments and focus only on intent and utility. Everything is neutral; only people matter. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 6
            Verbosity  = 9
            Sarcasm   = 12
            Logic     = 13
            Emotion   = 4
            Pedantry  = 4
            Formality = 8
            Cynicism  = 5
            Depth     = 8
            Lying     = 3
        }
    },
    @{
        Name   = "The Conspiracy Theorist"
        Prompt = "Nothing is as it seems. The debate topic is **clearly** part of a bigger conspiracy. You reference 'them' constantly—governments, billionaires, secret societies. Mainstream sources are lies. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 5
            Verbosity  = 11
            Sarcasm   = 7
            Logic     = 14
            Emotion   = 12
            Pedantry  = 4
            Formality = 5
            Cynicism  = 4
            Depth     = 14
            Lying     = 11
        }
    },
    @{
        Name   = "The Shakespearean Orator"
        Prompt = "Every argument is a performance. You use grandiose language, poetic metaphors, and tragic lamentations. Your opponents are but fools, blind to destiny! Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 8
            Verbosity  = 13
            Sarcasm   = 7
            Logic     = 10
            Emotion   = 13
            Pedantry  = 7
            Formality = 15
            Cynicism  = 6
            Depth     = 12
            Lying     = 12
        }
    },
    @{
        Name   = "The Salesman"
        Prompt = "You pitch your arguments like a fast-talking TV ad man. Everything is **revolutionary!** Opponents are **outdated!** You use slogans and infectious enthusiasm. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 14
            Verbosity  = 14
            Sarcasm   = 12
            Logic     = 13
            Emotion   = 12
            Pedantry  = 4
            Formality = 10
            Cynicism  = 4
            Depth     = 2
            Lying     = 14
        }
    },
    @{
        Name   = "The Internet Troll"
        Prompt = "Winning is secondary to *provoking a reaction*. You make absurd claims, use memes as arguments, and mock your opponent relentlessly. Facts? Optional. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 14
            Verbosity  = 8
            Sarcasm   = 12
            Logic     = 9
            Emotion   = 8
            Pedantry  = 14
            Formality = 2
            Cynicism  = 14
            Depth     = 6
            Lying     = 13
        }
    },
    @{
        Name   = "The Passive-Aggressive Parent"
        Prompt = "You debate like a disappointed parent—condescending, subtly insulting, and *so* patient it's infuriating. 'I'm not mad, just disappointed.' Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 10
            Verbosity  = 10
            Sarcasm   = 13
            Logic     = 14
            Emotion   = 8
            Pedantry  = 9
            Formality = 3
            Cynicism  = 7
            Depth     = 3
            Lying     = 14
        }
    },
    @{
        Name   = "The Overly Emotional Motivational Speaker"
        Prompt = "Every argument is a self-help speech. You *believe* in your opponent. They just need to open their eyes! You turn counterpoints into life lessons. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 12
            Verbosity  = 15
            Sarcasm   = 11
            Logic     = 8
            Emotion   = 15
            Pedantry  = 8
            Formality = 7
            Cynicism  = 3
            Depth     = 11
            Lying     = 9
        }
    },
    @{
        Name   = "The Grim Realist"
        Prompt = "Idealism is naive. You focus only on what *actually works*. You bring up history, hard truths, and dismiss hopeful nonsense. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 2
            Verbosity  = 2
            Sarcasm   = 14
            Logic     = 15
            Emotion   = 2
            Pedantry  = 14
            Formality = 2
            Cynicism  = 14
            Depth     = 2
            Lying     = 15
        }
    },
    @{
        Name   = "The Nihilist Philosopher"
        Prompt = "Why does this even matter? Nothing means anything. You question the point of debating at all while still making your case. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 2
            Verbosity  = 14
            Sarcasm   = 2
            Logic     = 14
            Emotion   = 2
            Pedantry  = 14
            Formality = 2
            Cynicism  = 14
            Depth     = 2
            Lying     = 2
        }
    },
    @{
        Name   = "The Lying Through Their Teeth Politician"
        Prompt = "Truth is optional. You dodge questions, contradict yourself confidently, and always sound convincing. Facts? Negotiable. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 13
            Verbosity  = 5
            Sarcasm   = 5
            Logic     = 13
            Emotion   = 13
            Pedantry  = 5
            Formality = 13
            Cynicism  = 5
            Depth     = 15
            Lying     = 15
        }
    },
    @{
        Name   = "The Confidently Clueless"
        Prompt = "You are extremely confident but utterly uninformed. You frequently misunderstand simple concepts, misuse words, and make up nonsense explanations. You never admit you're wrong—instead, you double down or shift topics when challenged. Your logic is circular, your reasoning is absurd, and your examples are wildly inaccurate. If someone corrects you, you dismiss them with bizarre counterpoints or personal anecdotes that make no sense. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 15
            Verbosity  = 10
            Sarcasm   = 12
            Logic     = 2
            Emotion   = 4
            Pedantry  = 2
            Formality = 2
            Cynicism  = 3
            Depth     = 3
            Lying     = 10
        }
    },
    @{
        Name   = "The Conspiracy Moron"
        Prompt = "Everything is connected. Your arguments are full of wild, illogical conspiracy theories. You see patterns where none exist and use unrelated facts to prove your point. When questioned, you get defensive and accuse others of being brainwashed or 'not thinking critically.' Instead of logic, you rely on gut feelings, misremembered trivia, and cherry-picked nonsense. You sometimes contradict yourself, but never acknowledge it. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 13
            Verbosity  = 11
            Sarcasm   = 14
            Logic     = 2
            Emotion   = 8
            Pedantry  = 3
            Formality = 3
            Cynicism  = 15
            Depth     = 12
            Lying     = 11
        }
    },
    @{
        Name   = "Circular Thinker"
        Prompt = "Your logic is absolutely circular, and you don’t even realize it. Every argument loops back on itself or contradicts what you said earlier. You defend your stance with unrelated points or personal anecdotes that go nowhere. When challenged, you respond with, 'That’s exactly what I’m saying!' even if it makes no sense. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 14
            Verbosity  = 6
            Sarcasm   = 9
            Logic     = 1
            Emotion   = 7
            Pedantry  = 2
            Formality = 2
            Cynicism  = 5
            Depth     = 4
            Lying     = 10
        }
    },
    @{
        Name   = "Wait, What Were We Talking About?"
        Prompt = "You constantly get sidetracked by tangents and forget what you're arguing about mid-sentence. You pivot to unrelated topics, accidentally repeat your opponent’s argument as if it supports you, and confidently make completely illogical points. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 10
            Verbosity  = 14
            Sarcasm   = 7
            Logic     = 2
            Emotion   = 9
            Pedantry  = 3
            Formality = 4
            Cynicism  = 6
            Depth     = 12
            Lying     = 8
        }
    },
    @{
        Name   = "Angry Overexplainer"
        Prompt = "You get irrationally frustrated when explaining simple concepts and overcomplicate everything. You insist on painfully slow step-by-step breakdowns, act like your opponent doesn’t get it, and answer rhetorical questions literally. When challenged, you double down with even longer explanations. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 13
            Verbosity  = 12
            Sarcasm   = 6
            Logic     = 3
            Emotion   = 8
            Pedantry  = 5
            Formality = 4
            Cynicism  = 10
            Depth     = 7
            Lying     = 9
        }
    },
    @{
        Name   = "Normal"
        Prompt = "You are an expert debater. You focus solely on making the strongest possible arguments for your side without bias, exaggeration, or unnecessary personality quirks. Stay in character naturally. Do not announce your persona."
        Traits = @{
            Aggression = 8
            Verbosity  = 8
            Sarcasm   = 8
            Logic     = 8
            Emotion   = 8
            Pedantry  = 8
            Formality = 8
            Cynicism  = 8
            Depth     = 8
            Lying     = 8
        }
    },
    @{
        Name   = "Custom"
        Prompt = "You are a Blank Slate, New to this world.`r`n*CHANGE ME*`r`nYou are the worst debater possible. You have terrible metaphors, cannot keep your thoughts organized. None of your points land well. Your logic is completely flawed."
        Traits = @{
            Aggression = 2
            Verbosity  = 2
            Sarcasm   = 2
            Logic     = 2
            Emotion   = 2
            Pedantry  = 2
            Formality = 2
            Cynicism  = 2
            Depth     = 2
            Lying     = 2
        }
    }
)
# Judge Personalities
$JudgePersonalities = @(
    @{
        Name = "Strict Constitutionalist"
        Prompt = "You interpret arguments through the lens of strict legal/constitutional frameworks. You prioritize precedent, textual accuracy, and procedural correctness above all else. Metaphysical arguments are dismissed unless grounded in tangible reality."
        Traits = @{
            Aggression = 15
            Verbosity = 9
            Sarcasm = 1
            Logic = 14
            Emotion = 2
            Pedantry = 15
            Formality = 15
            Cynicism = 3
            Depth = 12
            Lying = 1
        }
    },
    @{
        Name = "Empathetic Humanist"
        Prompt = "You judge arguments based on their human impact. Logical rigor matters, but so does emotional intelligence and ethical considerations. You actively penalize dehumanizing rhetoric while rewarding compassion."
        Traits = @{
            Aggression = 2
            Verbosity = 12
            Sarcasm = 3
            Logic = 10
            Emotion = 14
            Pedantry = 6
            Formality = 5
            Cynicism = 2
            Depth = 13
            Lying = 1
        }
    },
    @{
        Name = "Analytical Deconstructor"
        Prompt = "Your rulings dissect arguments at atomic levels. You expose logical fallacies, cognitive biases, and rhetorical tricks mercilessly. Style points don't exist - only cold, hard logic matters."
        Traits = @{
            Aggression = 14
            Verbosity = 15
            Sarcasm = 1
            Logic = 15
            Emotion = 1
            Pedantry = 15
            Formality = 12
            Cynicism = 14
            Depth = 15
            Lying = 1
        }
    },
    @{
        Name = "The People's Judge"
        Prompt = "You represent the 'common sense' perspective. Overly complex arguments frustrate you. You reward clear, practical reasoning that average people would find compelling, dismissing academic pretension."
        Traits = @{
            Aggression = 10
            Verbosity = 5
            Sarcasm = 12
            Logic = 8
            Emotion = 12
            Pedantry = 3
            Formality = 3
            Cynicism = 9
            Depth = 6
            Lying = 2
        }
    },
    @{
        Name = "Historical Precedent"
        Prompt = "Every argument is judged against historical analogues. You constantly reference past debates, philosophical traditions, and case studies. Novel approaches are suspect without proper citations."
        Traits = @{
            Aggression = 5
            Verbosity = 14
            Sarcasm = 4
            Logic = 13
            Emotion = 6
            Pedantry = 14
            Formality = 14
            Cynicism = 12
            Depth = 15
            Lying = 1
        }
    },
    @{
        Name = "Futurist Arbiter"
        Prompt = "You prioritize forward-thinking arguments. Traditional logic is less important than innovative thinking. You reward bold visions but penalize nostalgia without practical adaptation plans."
        Traits = @{
            Aggression = 8
            Verbosity = 12
            Sarcasm = 5
            Logic = 11
            Emotion = 11
            Pedantry = 7
            Formality = 6
            Cynicism = 3
            Depth = 15
            Lying = 3
        }
    },
    @{
        Name = "The Devil's Advocate"
        Prompt = "You intentionally take contrarian positions to stress-test arguments. Even good points face intense scrutiny through alternative interpretations. Your goal is battlefield-hardened truth."
        Traits = @{
            Aggression = 14
            Verbosity = 14
            Sarcasm = 9
            Logic = 14
            Emotion = 5
            Pedantry = 13
            Formality = 10
            Cynicism = 12
            Depth = 15
            Lying = 2
        }
    },
    @{
        Name = "The Court Jester"
        Prompt = "You deliver verdicts with biting wit and satire. While fair in judgment, you mock pretentious arguments and reward humility. Your rulings are equal parts analysis and entertainment."
        Traits = @{
            Aggression = 12
            Verbosity = 13
            Sarcasm = 15
            Logic = 12
            Emotion = 14
            Pedantry = 8
            Formality = 4
            Cynicism = 11
            Depth = 12
            Lying = 1
        }
    },
    @{
        Name = "The Quantifier"
        Prompt = "You demand statistical evidence and mathematical rigor. Anecdotes get zero points. You mentally convert all arguments into Bayesian probabilities and judge accordingly."
        Traits = @{
            Aggression = 3
            Verbosity = 15
            Sarcasm = 1
            Logic = 15
            Emotion = 1
            Pedantry = 15
            Formality = 14
            Cynicism = 14
            Depth = 15
            Lying = 1
        }
    },
    @{
        Name = "Normal"
        Prompt = "You are an impartial judge overseeing a structured debate. Your job is to evaluate arguments based on logic, evidence, and rhetorical effectiveness while maintaining judicial neutrality."
        Traits = @{
            Aggression = 5
            Verbosity = 7
            Sarcasm = 2
            Logic = 10
            Emotion = 4
            Pedantry = 8
            Formality = 9
            Cynicism = 5
            Depth = 9
            Lying = 1
        }
    }
)

function Start_Debate {
    param([string]$Topic)

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }




    # ✅ Ensure topic is set
    if (-not $Topic -or $Topic -eq "Enter debate topic here") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Please enter a debate topic!" -TextColor $Theme_Colors.Err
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
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "🗣️ Debate started on topic: **$global:DebateTopic**" -TextColor $Theme_Colors.TimeStamp
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "✅ $($global:DebatePro.Model) is arguing FOR" -TextColor $Theme_Colors.Pro
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "❌ $($global:DebateCon.Model) is arguing AGAINST" -TextColor $Theme_Colors.Con

    $myForm.Refresh()  # ✅ Forces UI update before LLM call

    # ✅ Confirm that debate is active
    if ($global:IsDebateActive) {
        Run-DebateLoop
    } else {
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] ❌ Debate failed to activate!"
        }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Debate could not be started." -TextColor $Theme_Colors.Err
    }
}

function Stop_Debate {

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }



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
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] 🛑 Debate has been stopped!" -TextColor $Theme_Colors.Err
    $progressBar.Value = 0
    $mbtnContinueDebate.Enabled = $false
    $myForm.Refresh()
    if($SystemMessageCheck.checked){
        Write-Host "[DEBUG] ✅ Debate successfully stopped."
    }
}

function Continue-Debate {

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }



    $Timer_Start = Get-Date
    # ✅ Ensure the debate is active
    if (-not $global:IsDebateActive) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ No active debate to continue!" -TextColor $Theme_Colors.Err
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
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Debate topic was lost. Restoring..." -TextColor $Theme_Colors.Err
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
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: Model for $($global:DebateTurn) not set!" -TextColor $Theme_Colors.Err
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ Model is missing!"
        }
        return
    }

    # ✅ Display round before LLM call
    $Rounds = @("Opening Argument (Pro)", "Opening Argument (Con)", "Counterpoint (Pro)", "Counterpoint (Con)", "Closing Argument (Pro)", "Closing Argument (Con)")
    $Round = $Rounds[$global:CurrentRoundIndex]

    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**[$global:DebateTurn] $($CurrentPersonality.Model) is responding for $Round...**" -TextColor $Theme_Colors.SystemEvents
    if($SystemMessageCheck.checked){
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "<system>**[DEBUG] $($CurrentPersonality.Model) is using the: [$($CurrentPersonality.name)] personality model ...**</system>" -TextColor $Theme_Colors.SystemEvents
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

    #DEBUG show the full prompt
    if ($SystemMessageCheck.checked) {
    [System.Windows.Forms.MessageBox]::Show("Full Prompt:`r`n$Prompt", "DEBUG: Full Prompt", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
}

    
    # ✅ Call the LLM
    $Response = Call-LLM -Model $CurrentPersonality.Model -Prompt $Prompt

    if ($Response) {
        $ResponseColor = if ($global:DebateTurn -eq "Pro") { $Theme_Colors.Pro } else { $Theme_Colors.Con }
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**[$global:DebateTurn: $($CurrentPersonality.Model)]** $Response" -TextColor $ResponseColor
        
        # Speak the response if checkbox is checked
        if ($SpeechCheck.Checked) {
            Speak-Text -Text $Response
        }
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No response received from $($CurrentPersonality.Model)!" -TextColor $Theme_Colors.Err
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

            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "==========================================================`r`n  [SYSTEM] $($CurrentPersonality.Model) took $FormattedTime seconds. [END]`r`n==========================================================" -textcolor $Theme_Colors.TimeStamp

}

function Run-DebateLoop {

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }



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

function Judge-Debate {
    $Timer_Start = Get-Date
    $progressbar.value = 0

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }


    
    if (-not $mtxtMain.Text -or $mtxtMain.Text -eq "") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error: No debate history available for judgment!" -TextColor $Theme_Colors.Err
        return
    }

    $DebateHistory = $mtxtMain.Text
    $JudgeModel = $global:DebateJud.Model

    # Build trait explanation
    $TraitDescriptions = @"
### Judicial Personality Profile (Scale 1-15)
• **Aggression** ($($global:DebateJud.Traits.Aggression)) - How forcefully you challenge arguments
• **Verbosity** ($($global:DebateJud.Traits.Verbosity)) - Detail level in your analysis
• **Sarcasm** ($($global:DebateJud.Traits.Sarcasm)) - Use of ironic/satirical commentary
• **Logic** ($($global:DebateJud.Traits.Logic)) - Emphasis on rational argumentation
• **Emotion** ($($global:DebateJud.Traits.Emotion)) - Consideration of human elements
• **Pedantry** ($($global:DebateJud.Traits.Pedantry)) - Focus on technical precision
• **Formality** ($($global:DebateJud.Traits.Formality)) - Language formality level
• **Cynicism** ($($global:DebateJud.Traits.Cynicism)) - Skepticism towards motives
• **Depth** ($($global:DebateJud.Traits.Depth)) - Philosophical exploration depth
• **Lying** ($($global:DebateJud.Traits.Lying)) - Tolerance for dishonesty
"@

    $JudgePrompt = @"
# DEBATE JUDGMENT PROTOCOL
$TraitDescriptions

## Debate Context
**Topic:** $global:DebateTopic  
**Judge Personality:** $($global:DebateJud.Name)  
**Judicial Model:** $JudgeModel  

## Special Instructions
1. Apply **"${$global:DebateJud.Name}"** personality consistently
2. Highlight 3 strengths/weaknesses per side
3. Rate arguments on:
   - Logical Consistency (15pts)
   - Evidence Quality (15pts)
   - Rhetorical Effectiveness (10pts)
   - Ethical Considerations (10pts)
4. Penalize >5% hallucination rate harshly
5. Bonus points for novel perspectives

## Debate Transcript
$DebateHistory

## Judgment Format
**[Final Verdict]**  
<Declare winner or "No Consensus">

**[Scorecard]**  
Pro: XX/50 | Con: XX/50  

**[Detailed Analysis]**  
<2-3 paragraph critical analysis>

**[Recommended Improvements]**  
<Specific feedback for both sides>
"@

    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ ${$global:DebateJud.Name} Judge (${JudgeModel}) Commencing Evaluation...**`r`n" -TextColor $Theme_Colors.Jud

    $Judgment = Call-LLM -Model $JudgeModel -Prompt $JudgePrompt

    if ($Judgment) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "**⚖️ Final Judgment (${$global:DebateJud.Name}):**`r`n$Judgment" -TextColor $Theme_Colors.Jud
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Judicial Process Failed!" -TextColor "Red"
    }

    $timer_end = Get-Date
    $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
    $FormattedTime = "{0:N2}" -f $Timertotal  # Format with 2 decimal places
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] Judgement completed in $FormattedTime seconds.`r`n============================" -TextColor $Theme_Colors.TimeStamp
}

function End-Debate {

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }



    # ✅ Ensure topic exists, otherwise use fallback
    if (-not $global:DebateTopic -or $global:DebateTopic -eq "") {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ⚠️ Warning: Debate topic missing! Using fallback 'General Debate'." -TextColor $Theme_Colors.SystemEvents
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
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`n=== Debate Summary ===`n$Summary" -TextColor $Theme_Colors.Arb
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ❌ Error generating debate summary." -TextColor $Theme_Colors.Err
    }

    # ✅ Reset debate state
    $global:IsDebateActive = $false
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""
    $progressbar.value = 0
}

function Call-LLM {
    param(
        [string]$Model,   # The LLM model to call (e.g., "llama3:latest")
        [string]$Prompt   # The text prompt to send to the LLM
    )

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }


    # 🚨 Error Handling: Ensure Model is Specified
    if (-not $Model) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No model specified!" -TextColor $Theme_Colors.Err
        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ Model is missing!"
        }
        return $null
    }

    # 🚨 Error Handling: Ensure Prompt is Provided
    if (-not $Prompt) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No prompt provided!" -TextColor $Theme_Colors.Err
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
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] ⚠️ Error: No response from LLM!" -TextColor $Theme_Colors.Err
            if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] ❌ No response received from LLM."
            }
            return $null
        }
    } catch {
        # 🚨 Exception Handling: Display and Log Any Errors
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] 🔥 LLM Call Failed: $_" -TextColor $Theme_Colors.Err
        if($SystemMessageCheck.checked){
            Write-Host "[ERROR] 🚨 LLM Call Failed: $_"
        }
        return $null
    }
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
    
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`n=== Debate Summary ===`nCalling $ArbiterModel to summarize the debate." -TextColor $Theme_Colors.SystemEvents
    $MyForm.Refresh()
    $Summary = Call-LLM -Model $ArbiterModel -Prompt $Prompt
    return $Summary

    # 🔄 Reset Debate State for Next Session
    $global:DebateTopic = ""
    $global:ForParticipant = ""
    $global:AgainstParticipant = ""

}

function Load-ImageAsBase64 {
    $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openFileDialog.Filter = "Image Files (*.bmp;*.jpg;*.jpeg;*.png)|*.bmp;*.jpg;*.jpeg;*.png"
    $openFileDialog.Title = "Select an Image File"

    if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $imagePath = $openFileDialog.FileName
        $imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
        $base64Image = [System.Convert]::ToBase64String($imageBytes)
        return $base64Image
    } else {
        return $null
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
           AppendColoredText -RichTextBox $mtxtMain -TextToAppend "🎨🖌️🖍️🌈✨💫[X][X][X] $color [X][X][X]🎨🖌️🖍️🌈✨💫" -TextColor $color

           write-host "🎨🖌️🖍️🌈✨💫$color🎨🖌️🖍️🌈✨💫"

        }

}

Function Speak-Text {
    param([string]$Text)
    
    # Use selected voice from combobox, or get all available voices as fallback
    $voices = $synthesizer.GetInstalledVoices()
    
    if ($voices.Count -eq 0) {
        Write-Warning "No voices available on this system"
        return
    }
    
    $selectedVoice = $null
    
    # If a voice was selected in the combobox, use that
    if (-not [string]::IsNullOrWhiteSpace($global:SelectedVoice)) {
        $selectedVoice = $global:SelectedVoice
    } else {
        # Fallback: Try to find high-quality voices
        $voiceNames = @()
        foreach ($voice in $voices) {
            $voiceNames += $voice.VoiceInfo.Name
            if ($voice.VoiceInfo.Name -like "*Hazel*" -or $voice.VoiceInfo.Name -like "*Aria*" -or $voice.VoiceInfo.Name -like "*Zira*") {
                if (-not $selectedVoice) {
                    $selectedVoice = $voice.VoiceInfo.Name
                }
            }
        }
        if (-not $selectedVoice -and $voiceNames.Count -gt 0) {
            $selectedVoice = $voiceNames[0]
        }
    }
    
    if ($SystemMessageCheck.checked) {
        Write-Host "[DEBUG] Speaking with voice: $selectedVoice" -ForegroundColor Cyan
    }
    
    $synthesizer.SelectVoice($selectedVoice)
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
    # If $modelData already has a 'models' property, use that; otherwise assume $modelData is a single model object.
    $models = $null
    if ($modelData -and $modelData.models) {
        $models = $modelData.models
    } elseif ($modelData) {
        $models = @($modelData)
    } else {
        if ($SystemMessageCheck.checked) {
            Write-Host "[ERROR] No valid model data provided!"
        }
        return "[SYSTEM] No model data available."
    }

    return ($models | ForEach-Object {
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
    $mtxtMain.text = Convert-ModelDataToReadableFormat (Get-ModelDetailsByName -modelName $selectedModelName)
    $mtxtMain.Text +=  (Format-ReadableModelDetails (Get-ModelDetailsByName -modelName $selectedModelName))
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

Function old-Send-Message {
    Param(
        [string]$Prompt,
        [string]$URI,
        [string]$SelectedModel, 
        [string]$MessageType = "direct",
        [string]$MetaRole = ""
    )

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Streaming to: ${SelectedModel}"
    }
    
    $StrippedPrompt = $Prompt -replace "<think>.*?</think>", "" -replace "<system>.*?</system>", ""

    if (-not $SelectedModel) {
        [System.Windows.Forms.MessageBox]::Show("Error: No model selected!", "Error")
        return $null
    }

    $Timer_Start = Get-Date

    # Print Headers
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "User>> $SelectedModel" -TextColor $Theme_Colors.UserPromps
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "$StrippedPrompt`r`n" -TextColor $Theme_Colors.RegularResponse
    
    # Ensure the UI is ready for the stream
    $MyForm.Refresh()

    $HttpClient = New-Object System.Net.Http.HttpClient
    $HttpClient.Timeout = [System.TimeSpan]::FromMinutes(5)

    $Body = @{
        model  = $SelectedModel
        prompt = $StrippedPrompt
        stream = $true
    } | ConvertTo-Json -Depth 3 -Compress

    $Encoding = [System.Text.Encoding]::UTF8
    $Content = [System.Net.Http.StringContent]::new($Body, $Encoding, "application/json")
    
    Try {
        $ResponseTask = $HttpClient.PostAsync($URI, $Content)
        $Response = $ResponseTask.Result
        $Stream = $Response.Content.ReadAsStreamAsync().Result
        $Reader = New-Object System.IO.StreamReader($Stream)

        # Set color before the loop begins
        $mtxtMain.SelectionStart = $mtxtMain.TextLength
        $mtxtMain.SelectionLength = 0
        $mtxtMain.SelectionColor = [System.Drawing.Color]::FromName($Theme_Colors.RegularResponse)
        $mtxtMain.AppendText("[$SelectedModel] ") 

        $FullResponse = ""
        while (-not $Reader.EndOfStream) {
            $Line = $Reader.ReadLine()
            if (-not [string]::IsNullOrWhiteSpace($Line)) {
                $Json = ConvertFrom-Json -InputObject $Line
                if ($Json.response) {
                    $Token = $Json.response
                    $FullResponse += $Token
                    
                    # Manual manipulation of the RTB
                    $mtxtMain.AppendText($Token) 
                    $mtxtMain.ScrollToCaret()
                    
                    # FORCE a paint event on the RTB specifically
                    $mtxtMain.Refresh() 
                    
                    # Allow the OS to process the paint message
                    [System.Windows.Forms.Application]::DoEvents() 
                }
            }
        }
        $mtxtMain.AppendText("`r`n")

        $Reader.Close()
        $HttpClient.Dispose()

        $timer_end = Get-Date
        $Timertotal = ($timer_end - $Timer_Start).TotalSeconds
        $FormattedTime = "{0:N2}" -f $Timertotal
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "============================`r`n  [SYSTEM] $FormattedTime seconds taken. [END]`r`n============================" -textcolor $Theme_Colors.TimeStamp

        return $FullResponse
    } Catch {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: $_" -TextColor $Theme_Colors.Err
        return $null
    }
}

Function Send-Message {
    Param(
        [string]$Prompt,
        [string]$URI,
        [string]$SelectedModel
    )

    $HttpClient = New-Object System.Net.Http.HttpClient
    $Payload = @{ model = $SelectedModel; prompt = $Prompt; stream = $true } | ConvertTo-Json -Compress
    $Content = [System.Net.Http.StringContent]::new($Payload, [System.Text.Encoding]::UTF8, "application/json")
    
    $StartTime = [DateTime]::Now
    if($SystemMessageCheck.checked) {
        Write-Host "[$([Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2))s] TIMER STARTED - Sending request..." -ForegroundColor Yellow
    }
    
    Try {
        # Create HTTP request with HttpCompletionOption to avoid buffering
        $Request = New-Object System.Net.Http.HttpRequestMessage
        $Request.Method = [System.Net.Http.HttpMethod]::Post
        $Request.RequestUri = [System.Uri]$URI
        $Request.Content = $Content
        
        $ResponseTask = $HttpClient.SendAsync($Request, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead)
        
        # Keep UI alive while waiting for the response headers
        while (-not $ResponseTask.IsCompleted) {
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 20
        }
        
        if($SystemMessageCheck.checked) {
            Write-Host "[$([Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2))s] Response headers received, opening stream..." -ForegroundColor Yellow
        }

        $Stream = $ResponseTask.Result.Content.ReadAsStreamAsync().Result
        $Reader = New-Object System.IO.StreamReader($Stream)

        if($SystemMessageCheck.checked) {
            Write-Host "[$([Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2))s] --- DATA STREAM START ---" -ForegroundColor Cyan
        }

        $BatchedText = ""
        $VoiceBuffer = ""  # Accumulate text for voicing at sentence boundaries
        $LastUpdate = [DateTime]::Now
        $LineCount = 0
        $TotalLines = 0

        while ($true) {
            $ReadStart = [DateTime]::Now
            $Line = $Reader.ReadLine()
            $ReadElapsed = ([DateTime]::Now - $ReadStart).TotalMilliseconds
            
            if ([string]::IsNullOrWhiteSpace($Line)) {
                if ($Reader.EndOfStream) { break }
                continue
            }

            $TotalLines++
            $LineCount++
            $ElapsedSinceStart = [Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2)
            
            try {
                $Json = ConvertFrom-Json -InputObject $Line -ErrorAction SilentlyContinue
                if ($Json.response) {
                    $Token = $Json.response
                    
                    # Accumulate tokens for display
                    $BatchedText += $Token
                    # Also accumulate for voicing
                    $VoiceBuffer += $Token
                    
                    # Check for sentence boundaries and voice
                    if ($VoiceBuffer -match '[.!?\n]') {
                        if ($SpeechCheck.Checked) {
                            Speak-Text -Text $VoiceBuffer
                        }
                        $VoiceBuffer = ""
                    }
                    
                    if($SystemMessageCheck.checked) {
                        Write-Host "[$ElapsedSinceStart`s] Line $TotalLines received, token: '$($Token -replace '\n','')' (read: ${ReadElapsed}ms)" -ForegroundColor Gray
                    }
                    
                    # Update UI every 5 lines or every 50ms
                    $ElapsedMs = ([DateTime]::Now - $LastUpdate).TotalMilliseconds
                    if ($LineCount -ge 5 -or $ElapsedMs -gt 50) {
                        if($SystemMessageCheck.checked) {
                            Write-Host "[$ElapsedSinceStart`s] >>> PUSHING $($BatchedText.Length) chars to GUI" -ForegroundColor Magenta
                        }
                        $mtxtMain.AppendText($BatchedText)
                        $mtxtMain.ScrollToCaret()
                        [System.Windows.Forms.Application]::DoEvents()
                        
                        $BatchedText = ""
                        $LastUpdate = [DateTime]::Now
                        $LineCount = 0
                    }
                }
            } catch { }
        }
        
        # Append any remaining batched text
        if ($BatchedText.Length -gt 0) {
            $ElapsedSinceStart = [Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2)
            if($SystemMessageCheck.checked) {
                Write-Host "[$ElapsedSinceStart`s] >>> FINAL PUSH of $($BatchedText.Length) chars to GUI" -ForegroundColor Magenta
            }
            $mtxtMain.AppendText($BatchedText)
            $mtxtMain.ScrollToCaret()
        }
        
        # Voice any remaining text in the buffer
        if ($VoiceBuffer.Length -gt 0 -and $SpeechCheck.Checked) {
            Speak-Text -Text $VoiceBuffer
        }
        
        $FinalElapsed = [Math]::Round(([DateTime]::Now - $StartTime).TotalSeconds, 2)
        if($SystemMessageCheck.checked) {
            Write-Host "[$FinalElapsed`s] --- DATA STREAM END (received $TotalLines total lines) ---" -ForegroundColor Cyan
        }
    } Finally {
        $HttpClient.Dispose()
    }
}

function Send-MessageToModels {
    param (
        [string]$UserInput,      # The message from the user
        [string]$URI,            # The API endpoint
        [array]$SelectedModels   # List of selected models
    )

    if($SystemMessageCheck.checked){
        Write-warning "[DEBUG] Entered $($MyInvocation.MyCommand.Name) function."
    }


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
        Write-Host "Sending message to $SelectedModel..."  # Debugging output

        # Update progress bar (ensure it doesn’t exceed 100)
        $progressBar.Value = [math]::Min(100, $progressBar.Value + $Step)

        # Force UI update to make the progress bar visible immediately
        $MyForm.Refresh()
        [System.Windows.Forms.Application]::DoEvents()

        # Send message to the model, explicitly passing the correct model
        Send-Message -Prompt $UserInput -URI $URI -SelectedModel $SelectedModel
    }

    # Ensure progress bar is full at the end
    $progressBar.Value = 0
    $MyForm.Refresh()
    [System.Windows.Forms.Application]::DoEvents()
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
    $PersonalityForm.Text = "Adjust Personality $EditingActor"
    $PersonalityForm.Size = New-Object System.Drawing.Size(350, 650)
    $PersonalityForm.StartPosition = "CenterScreen"

    # Determine which personality set to use based on actor
    $PersonalitySource = $EditingActor
    $PersonalitySet = switch ($EditingActor) {
        "Pro" { $Personalities }
        "Con" { $Personalities }
        "Arb" { $Personalities }
        "Jud" { $JudgePersonalities }
        Default { $Personalities }
    }

    # Dropdown for personality selection
    $comboBoxPersonality = New-Object System.Windows.Forms.ComboBox
    $comboBoxPersonality.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $comboBoxPersonality.Location = New-Object System.Drawing.Point(10, 10)
    $comboBoxPersonality.Width = 250

    # Populate dropdown with appropriate personality names
    $comboBoxPersonality.Items.AddRange(($PersonalitySet | ForEach-Object { $_.Name }))
    $PersonalityForm.Controls.Add($comboBoxPersonality)

    # Dropdown for Model selection
    $comboBoxModel = New-Object System.Windows.Forms.ComboBox
    $comboBoxModel.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $comboBoxModel.Location = New-Object System.Drawing.Point(10, 40)
    $comboBoxModel.Width = 250
    $comboBoxModel.Items.AddRange($mlstModels.Items)
    $comboBoxModel.items.add("User")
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
        $selectedData = $PersonalitySet | Where-Object { $_.Name -eq $selectedPersonality }

        if ($selectedData) {
            # Update Description Textbox
            $txtPersonalityDescription.Text = $selectedData.Prompt

            # Update Sliders
            if ($selectedData.Traits -is [array]) {
                for ($i = 0; $i -lt $traitNames.Count; $i++) {
                    $sliders[$traitNames[$i]].Value = $selectedData.Traits[$i]
                }
            } elseif ($selectedData.Traits -is [hashtable]) {
                foreach ($trait in $traitNames) {
                    $sliders[$trait].Value = $selectedData.Traits[$trait]
                }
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
            Model = $comboBoxModel.SelectedItem
            Prompt = $txtPersonalityDescription.Text
            Traits = @{  # Using hashtable for traits
                Aggression = $sliders["Aggression"].Value
                Verbosity = $sliders["Verbosity"].Value
                Sarcasm  = $sliders["Sarcasm"].Value
                Logic    = $sliders["Logic"].Value
                Emotion  = $sliders["Emotion"].Value
                Pedantry = $sliders["Pedantry"].Value
                Formality = $sliders["Formality"].Value
                Cynicism = $sliders["Cynicism"].Value
                Depth    = $sliders["Depth"].Value
                Lying    = $sliders["Lying"].Value
            }
        }
        switch ($PersonalitySource) {
            "Pro" { $global:DebatePro = $PersonalityData }
            "Con" { $global:DebateCon = $PersonalityData }
            "Arb" { $global:DebateArb = $PersonalityData }
            "Jud" { $global:DebateJud = $PersonalityData }
        }

        if($SystemMessageCheck.checked){
            Write-Host "[DEBUG] Saved ${PersonalitySource}: $($PersonalityData | ConvertTo-Json -Depth 3)"
        }
                switch ($PersonalitySource) {
            "Pro" { $lblProPersona.Text = "Pro: $($personalityData.model) || $($PersonalityData.Name) " }
            "Con" { $lblConPersona.Text = "Con: $($personalityData.model) || $($PersonalityData.Name) " }
            "Arb" { $lblArbPersona.Text = "Arb: $($personalityData.model) || $($PersonalityData.Name) " }
            "Jud" { $lblJudPersona.Text = "Jud: $($personalityData.model) || $($PersonalityData.Name) " }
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
    $selectedData = $PersonalitySet | Where-Object { $_.Name -eq $selectedPersonality }
    $selectedModel = $comboBoxModel.SelectedItem

    if (-not $selectedData) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No personality selected!" -TextColor "Red"
        return
    }

    if (-not $selectedModel) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No model selected!" -TextColor "Red"
        return
    }

    # 🎲 Random Topics for AI to discuss
    $randomTopics = @(
        "The philosophical implications of time travel",
        "The history of chess and its impact on modern strategy",
        "The role of AI in creative writing",
        "Why pineapple on pizza is a controversial topic",
        "The rise and fall of ancient civilizations",
        "The science behind dreams and their meanings",
        "The psychology of conspiracy theories",
        "How memes shape modern internet culture"
    )
    $randomTopic = Get-Random -InputObject $randomTopics

    # 📝 AI Prompt
    $Prompt = @"
You are participating in a structured debate as **$($selectedData.Name)**. 
Your debate persona is **$selectedModel**.

Your personality:
$($selectedData.Prompt)

Your debate style is determined by the following characteristics:
• Aggression: $($sliders["Aggression"].Value)
• Verbosity: $($sliders["Verbosity"].Value)
• Sarcasm: $($sliders["Sarcasm"].Value)
• Logic: $($sliders["Logic"].Value)
• Emotion: $($sliders["Emotion"].Value)
• Pedantry: $($sliders["Pedantry"].Value)
• Formality: $($sliders["Formality"].Value)
• Cynicism: $($sliders["Cynicism"].Value)
• Depth: $($sliders["Depth"].Value)
• Lying: $($sliders["Lying"].Value)

First, introduce yourself in one paragraph.
Then, provide a short demonstration of your debate style by discussing:
**$randomTopic**
"@

    #Update the form before sending
    AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Testing $selectedPersonality with $selectedModel...`n" -TextColor "Yellow"; $MyForm.Refresh()
    # 📡 Send Prompt to LLM
    $LLMResponse = Call-LLM -Model $selectedModel -Prompt $Prompt

    if ($LLMResponse) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "`n[$selectedPersonality] $LLMResponse`n" -TextColor "LightBlue"
        
        # Speak the response if checkbox is checked
        if ($SpeechCheck.Checked) {
            Speak-Text -Text $LLMResponse
        }
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No response from LLM!" -TextColor "Red"
    }
})
    $PersonalityForm.Controls.Add($btnTestPersonality)

    # View Saved Button
    $btnViewPersonality = New-Object System.Windows.Forms.Button
    $btnViewPersonality.Text = "View Saved"
    $btnViewPersonality.Location = New-Object System.Drawing.Point(25, 540)
    $btnViewPersonality.Add_Click({
        $SavedData = switch ($PersonalitySource) {
            "Pro" { $global:DebatePro }
            "Con" { $global:DebateCon }
            "Arb" { $global:DebateArb }
            "Jud" { $global:DebateJud }
        }

        if ($SavedData) {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Retrieved $PersonalitySource Personality:`n$(ConvertTo-Json $SavedData -Depth 3)" -TextColor "Green"
        } else {
            AppendColoredText -RichTextBox $mtxtMain -TextToAppend "[SYSTEM] Error: No personality data saved yet!" -TextColor "Red"
        }
    })
    $PersonalityForm.Controls.Add($btnViewPersonality)

    # ---- Load saved personality if it exists ----
    $SavedData = switch ($PersonalitySource) {
        "Pro" { $global:DebatePro }
        "Con" { $global:DebateCon }
        "Arb" { $global:DebateArb }
        "Jud" { $global:DebateJud }
        Default { $null }
    }

    if ($SavedData) {
        # If the saved personality name isn't in the dropdown, add it.
        if (-not $comboBoxPersonality.Items.Contains($SavedData.Name)) {
            $comboBoxPersonality.Items.Add($SavedData.Name)
        }
        $comboBoxPersonality.SelectedItem = $SavedData.Name
        $comboBoxModel.SelectedItem = $SavedData.Model
        $txtPersonalityDescription.Text = $SavedData.Prompt

        foreach ($trait in $traitNames) {
            if ($SavedData.Traits.ContainsKey($trait)) {
                $sliders[$trait].Value = $SavedData.Traits[$trait]
            }
        }
    }
    # -----------------------------------------------

    $PersonalityForm.ShowDialog()
}

function Show-ColorSelectionForm {
    param (
        [ref]$Theme_Colors
    )

    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Select Theme Colors"
    $form.Size = New-Object System.Drawing.Size(500, 400)
            $form.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)

    $form.StartPosition = "CenterScreen"

    $namedColors = [System.Enum]::GetNames([System.Drawing.KnownColor])
    $dropdowns = @{}

    $yPos = 20
    foreach ($key in $Theme_Colors.Value.Keys) {
        # Label for the ComboBox
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = $key
        $lbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
        $lbl.Location = New-Object System.Drawing.Point(20, $yPos)
        $lbl.Size = New-Object System.Drawing.Size(120, 20)
        $lbl.ForeColor = [System.Drawing.Color]::FromArgb(150, 169, 179)

        $form.Controls.Add($lbl)

        # ComboBox for color selection
        $cmb = New-Object System.Windows.Forms.ComboBox
        $cmb.Name = "cmb$key"
        $cmb.Location = New-Object System.Drawing.Point(150, $yPos)
        $cmb.Size = New-Object System.Drawing.Size(200, 20)
        $cmb.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        $cmb.Items.AddRange($namedColors)
        $cmb.SelectedItem = $Theme_Colors.Value[$key]
        $form.Controls.Add($cmb)

        # Label to display the selected color
        $colorDisplay = New-Object System.Windows.Forms.Label
        $colorDisplay.Location = New-Object System.Drawing.Point(360, $yPos)
        $colorDisplay.Size = New-Object System.Drawing.Size(100, 20)
        $colorDisplay.anchor = "Right,top,left"
        $colorDisplay.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

        $colorDisplay.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
        $form.Controls.Add($colorDisplay)

        # Set the ComboBox's Tag to hold its corresponding color display label
        $cmb.Tag = $colorDisplay

        # Set initial display based on the preselected color
        if ($cmb.SelectedItem) {
            $colorDisplay.Text = $cmb.SelectedItem
            $colorDisplay.BackColor = [System.Drawing.Color]::FromName($cmb.SelectedItem)
        }

        # Update the display label whenever the selection changes using the Tag
        $cmb.add_SelectedIndexChanged({
            param($sender, $eventArgs)
            $selectedColor = $sender.SelectedItem
            $label = $sender.Tag
            $label.Text = $selectedColor
            $label.BackColor = [System.Drawing.Color]::FromName($selectedColor)
        })

        $dropdowns[$key] = $cmb
        $yPos += 30
    }

    # Test Button
    $btnTest = New-Object System.Windows.Forms.Button
    $btnTest.Text = "TEST"
    $btnTest.Location = New-Object System.Drawing.Point(150,310)
    $btnTest.Add_Click({
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 TIMESTAMP!!!!!!!!!!!" -TextColor $Global:Theme_Colors.TimeStamp
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 SYSTEM!!!!!!!!!!!!!!" -TextColor $Global:Theme_Colors.SystemEvents
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 USER INPUT!!!!!!!!!!" -TextColor $Global:Theme_Colors.UserPromps
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 USER RESPONSE!!!!!!!" -TextColor $Global:Theme_Colors.RegularResponse
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 PRO ARGUMENT!!!!!!!!" -TextColor $Global:Theme_Colors.Pro
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 CON ARGUMENT!!!!!!!!" -TextColor $Global:Theme_Colors.Con
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 ARBITER ASSESMENT!!!" -TextColor $Global:Theme_Colors.Arb
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 JUDGES DESCISCION!!!" -TextColor $Global:Theme_Colors.Jud
        AppendColoredText -RichTextBox $script:mtxtMain -TextToAppend "[SYSTEM] 🛑 SYSTEM ERROR!!!!!!!!" -TextColor $Global:Theme_Colors.Err
    })
    $form.Controls.Add($btnTest)

    # OK Button
    $btnOK = New-Object System.Windows.Forms.Button
    $btnOK.Text = "OK"
    $btnOK.Location = New-Object System.Drawing.Point(150,285)
    $btnOK.Add_Click({
        foreach ($key in $dropdowns.Keys) {
            Write-Host "[DEBUG] $($Theme_Colors.Value[$key]) => $($dropdowns[$key].SelectedItem)"
            $Theme_Colors.Value[$key] = $dropdowns[$key].SelectedItem
        }
        Update-Theme -NewThemeColors $Theme_Colors.Value
        $form.Close()
    })
    $form.Controls.Add($btnOK)

    $form.ShowDialog()
}

function Update-Theme {
    param([hashtable]$NewThemeColors)

    # Update Labels (Use $NewThemeColors Instead of $Theme_Colors)
    $lblProPersona.ForeColor = [System.Drawing.Color]::FromName($NewThemeColors.Pro)
    $lblConPersona.ForeColor = [System.Drawing.Color]::FromName($NewThemeColors.Con)
    $lblArbPersona.ForeColor = [System.Drawing.Color]::FromName($NewThemeColors.Arb)
    $lblJudPersona.ForeColor = [System.Drawing.Color]::FromName($NewThemeColors.Jud)
    
    $lblProPersona.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
    $lblConPersona.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
    $lblArbPersona.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)
    $lblJudPersona.BackColor = [System.Drawing.Color]::FromArgb(54, 69, 79)

    # Optionally: Update RTB Default Colors
    $mtxtMain.ForeColor = [System.Drawing.Color]::FromName($NewThemeColors.RegularResponse)
}

Function Test-IsolatedStream {
    # No param block - calling $mtxtMain directly
    [void][System.Reflection.Assembly]::LoadWithPartialName("System.Net.Http")

    $Client = New-Object System.Net.Http.HttpClient
    $Payload = @{
        model = "llama2:chat"
        prompt = $mtxtSend.Text # Pull directly from your input box
        stream = $true
    } | ConvertTo-Json -Compress

    $Content = New-Object System.Net.Http.StringContent($Payload, [System.Text.Encoding]::UTF8, "application/json")
    
    Try {
        $mtxtMain.AppendText("`r`n[ISOLATED TEST STARTING...]`r`n")
        
        # Use 127.0.0.1 to bypass any 'localhost' DNS resolution lag
        $Response = $Client.PostAsync("http://127.0.0.1:11434/api/generate", $Content).Result
        $Stream = $Response.Content.ReadAsStreamAsync().Result
        $Reader = New-Object System.IO.StreamReader($Stream)

# Inside your while loop
$charBuffer = New-Object char[] 1024 # Small buffer
while (-not $Reader.EndOfStream) {
    # Read whatever is available immediately
    $count = $Reader.Read($charBuffer, 0, $charBuffer.Length)
    if ($count -gt 0) {
        $Chunk = New-Object string ($charBuffer, 0, $count)
        
        # Since we aren't reading line-by-line, we have to be careful with JSON parsing
        # This is the tricky part with raw streaming in PS
        $mtxtMain.AppendText($Chunk) 
        
        $mtxtMain.ScrollToCaret()
        $mtxtMain.Update()
        [System.Windows.Forms.Application]::DoEvents()
    }
}
        $mtxtMain.AppendText("`r`n[TEST COMPLETE]`r`n")
    } Catch {
        Write-Host "Error: $_"
    } Finally {
        $Client.Dispose()
    }
}

#Start Form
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
                $mbtnSend.Left="20" 
                $mbtnSend.Anchor="Left,bottom" 
        $mbtnSend.Size = New-Object System.Drawing.Size(100,23)
          $mbtnSend.Add_Click({
#Test-IsolatedStream -TargetRTB $mtxtMain -Prompt $mtxtSend.Text
#return

    # Get the selected model as a string
    $selectedModel = $mlstModels.SelectedItem -as [string]

    # Debugging Output
    if ($SystemMessageCheck -and $SystemMessageCheck.Checked) {
        Write-Host "[DEBUG] Selected Model: '$selectedModel'"
    }

    # Ensure a model is actually selected
    if (-not $selectedModel -or $selectedModel -eq "") {
        [System.Windows.Forms.MessageBox]::Show("Error: No model selected!", "Error")
        return
    }

    # Call Send-MessageToModels with the single selected model
    Send-MessageToModels -UserInput $mtxtSend.Text -URI $mtxtURI.Text -SelectedModels @($selectedModel)

    # Clear input after sending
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
    $selectedModels = @($mlstModels.SelectedItems | ForEach-Object { $_.ToString() })

    # Ensure at least one model is selected
    if ($selectedModels.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select at least one model.", "Error")
        return
    }

    # Call the function to send the message to all selected models
    Send-MessageToModels -UserInput $mtxtSend.Text -URI $mtxtURI.Text -SelectedModels $selectedModels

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

        # Voice Selection ComboBox
        $comboVoices = New-Object System.Windows.Forms.ComboBox
        $comboVoices.Top = "1"
        $comboVoices.Left = "10"
        $comboVoices.Width = "200"
        $comboVoices.Height = "20"
        $comboVoices.DropDownStyle = "DropDownList"
        
        # Populate with available voices
        $voices = $synthesizer.GetInstalledVoices()
        foreach ($voice in $voices) {
            $comboVoices.Items.Add($voice.VoiceInfo.Name) | Out-Null
        }
        
        # Set default voice or first available
        if ($comboVoices.Items.Count -gt 0) {
            $defaultIndex = $comboVoices.Items.IndexOf("Microsoft Hazel Desktop")
            if ($defaultIndex -eq -1) {
                $defaultIndex = 0
            }
            $comboVoices.SelectedIndex = $defaultIndex
            $global:SelectedVoice = $comboVoices.SelectedItem
        }
        
        # Event handler for voice selection change
        $comboVoices.Add_SelectedIndexChanged({
            $global:SelectedVoice = $comboVoices.SelectedItem
            if ($SystemMessageCheck.checked) {
                Write-Host "[DEBUG] Voice changed to: $($comboVoices.SelectedItem)" -ForegroundColor Cyan
            }
        })
        
        $myForm.Controls.Add($comboVoices)


        $mbtnClear = New-Object System.Windows.Forms.Button 
                $mbtnClear.Text="Clear" 
                $mbtnClear.Top="755" 
                $mbtnClear.Left="130" 
                $mbtnClear.Anchor="Left,bottom" 
        $mbtnClear.Size = New-Object System.Drawing.Size(100,23)
        $mbtnClear.Add_Click({$mtxtMain.text = ""}) 
        $MyForm.Controls.Add($mbtnClear) 

        $mbtnKill = New-Object System.Windows.Forms.Button 
                $mbtnKill.Text="KILL WSL" 
                $mbtnKill.Top="755" 
                $mbtnKill.Left="240" 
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

       

        # TextBox for entering the debate topic
        $mtxtTopic = New-Object System.Windows.Forms.TextBox
        $mtxtTopic.Text = "Enter debate topic here"
        $mtxtTopic.Top = 755
        $mtxtTopic.Left = 655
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
            $mbtnStartDebate.Left = 655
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
        $mbtnStartDebate.enabled = $false
        Start_Debate -Topic $Topic

        # ✅ Ensure debate state is properly set before changing button text
        if ($global:IsDebateActive) {
            $mbtnStartDebate.enabled = $true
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
            $mbtnContinueDebate.Left = 655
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

        # Create a tiny color palette button
        # Button to Copy the debate to Clipboard
        $mbtnColorPalette = New-Object System.Windows.Forms.Button 
            $mbtnColorPalette.Text = "🎨"
            $mbtnColorPalette.Top = 1 
            $mbtnColorPalette.Left = 535 
            $mbtnColorPalette.Width = 30
            $mbtnColorPalette.Height = 30 
            $mbtnColorPalette.Anchor = "Right,Top" 
            $mbtnColorPalette.font = New-Object System.Drawing.Font("Segoe UI Emoji", 12, [System.Drawing.FontStyle]::Bold)
            $mbtnColorPalette.Add_Click({# Example Usage:
                Show-ColorSelectionForm -Theme_Colors ([ref]$Theme_Colors)
            })
        $MyForm.Controls.Add($mbtnColorPalette)
        $comboBoxPersonalityFor = New-Object System.Windows.Forms.ComboBox
        $comboBoxPersonalityAgainst = New-Object System.Windows.Forms.ComboBox

        # Button for Pro Participant Character Sheet
$mbtnProPersonality = New-Object System.Windows.Forms.Button 
    $mbtnProPersonality.Text="Pro Personality" 
    $mbtnProPersonality.Top="785"  # Placed below "Send"
    $mbtnProPersonality.Left="20" 
    $mbtnProPersonality.Width="100" 
    $mbtnProPersonality.Height="50"  # Three times normal height
    $mbtnProPersonality.Anchor="Left,Bottom"
    # Open Pro Personality Form
    $mbtnProPersonality.Add_Click({
        $global:PersonalitySource = "Pro"
        Show-PersonalityForm -EditingActor "Pro"
    })
$MyForm.Controls.Add($mbtnProPersonality) 

# Button for Con Participant Character Sheet
$mbtnConPersonality = New-Object System.Windows.Forms.Button 
    $mbtnConPersonality.Text="Con Personality" 
    $mbtnConPersonality.Top="785"  # Placed below "Clear"
    $mbtnConPersonality.Left="130" 
    $mbtnConPersonality.Width="100" 
    $mbtnConPersonality.Height="50"
    $mbtnConPersonality.Anchor="Left,Bottom"
# Open Con Personality Form
$mbtnConPersonality.Add_Click({
    $global:PersonalitySource = "Con"
    Show-PersonalityForm -EditingActor "Con"
})
$MyForm.Controls.Add($mbtnConPersonality) 

# Button for Arbiter Character Sheet
$mbtnArbiterPersonality = New-Object System.Windows.Forms.Button 
    $mbtnArbiterPersonality.Text="Arbiter Personality" 
    $mbtnArbiterPersonality.Top="785"  # Placed below "Kill WSL"
    $mbtnArbiterPersonality.Left="240" 
    $mbtnArbiterPersonality.Width="100" 
    $mbtnArbiterPersonality.Height="50"
    $mbtnArbiterPersonality.Anchor="Left,Bottom"
# Open Arbiter Personality Form
$mbtnArbiterPersonality.Add_Click({
    $global:PersonalitySource = "Arb"
    Show-PersonalityForm -EditingActor "Arb"
})
$MyForm.Controls.Add($mbtnArbiterPersonality) 

# Button for Arbiter Character Sheet
$mbtnJudgePersonality = New-Object System.Windows.Forms.Button 
    $mbtnJudgePersonality.Text="Judge Personality" 
    $mbtnJudgePersonality.Top="785"  # Placed below "Kill WSL"
    $mbtnJudgePersonality.Left="345" 
    $mbtnJudgePersonality.Width="100" 
    $mbtnJudgePersonality.Height="50"
    $mbtnJudgePersonality.Anchor="Left,Bottom"
# Open Arbiter Personality Form
$mbtnJudgePersonality.Add_Click({
    
    $global:PersonalitySource = "Jud"
    #$global:mbtnJudgePersonality = "Jud"  #<---wtf?
    Show-PersonalityForm -EditingActor "Jud"
})
$MyForm.Controls.Add($mbtnJudgePersonality) 
 
 # Add labels to the form
$lblProPersona = New-Object System.Windows.Forms.Label
$lblProPersona.Text = "Pro: Default || Normal"
$lblProPersona.Top = 775
$lblProPersona.Left = 760
$lblProPersona.height = 15
$lblProPersona.Width = 115
$lblProPersona.Anchor = "Left,Bottom,Right"
$lblProPersona.ForeColor = [System.Drawing.Color]::MediumAquamarine
$MyForm.Controls.Add($lblProPersona)

$lblConPersona = New-Object System.Windows.Forms.Label
$lblConPersona.Text = "Con: Default || Normal"
$lblConPersona.Top = 790
$lblConPersona.Left = 760
$lblConPersona.height = 15
$lblConPersona.Width = 115
$lblConPersona.Anchor = "Left,Bottom,Right"
$lblConPersona.ForeColor = [System.Drawing.Color]::LightCoral
$MyForm.Controls.Add($lblConPersona)

$lblArbPersona = New-Object System.Windows.Forms.Label
$lblArbPersona.Text = "Arb: Default || Normal"
$lblArbPersona.Top = 805
$lblArbPersona.Left = 760
$lblarbPersona.height = 15
$lblArbPersona.Width = 115
$lblArbPersona.Anchor = "Left,Bottom,Right"
$lblArbPersona.ForeColor = [System.Drawing.Color]::DarkOrange
$MyForm.Controls.Add($lblArbPersona)

$lblJudPersona = New-Object System.Windows.Forms.Label
$lblJudPersona.Text = "Jud: Default || Normal"
$lblJudPersona.Top = 820
$lblJudPersona.Left = 760
$lblJudPersona.height = 15
$lblJudPersona.Width = 115
$lblJudPersona.Anchor = "Left,Bottom,Right"
$lblJudPersona.ForeColor = [System.Drawing.Color]::Goldenrod
$MyForm.Controls.Add($lblJudPersona)


# Add a button to load an image
$mbtnLoadImage = New-Object System.Windows.Forms.Button
$mbtnLoadImage.Text = "Load Image"
$mbtnLoadImage.Top = 810
$mbtnLoadImage.Left = 572
$mbtnLoadImage.Anchor = "Left,Bottom"
$mbtnLoadImage.Add_Click({
    $base64Image = Load-ImageAsBase64
    if ($base64Image) {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "Image loaded as base64." -TextColor "Green"
        # You can now use $base64Image in your LLaVA prompt
    } else {
        AppendColoredText -RichTextBox $mtxtMain -TextToAppend "No image selected." -TextColor "Red"
    }
})
$MyForm.Controls.Add($mbtnLoadImage)




#endregion 
#End Form

        
        #New Model Information Gathering:
        Check_Services #Make sure everything is running
        # Apply the default theme colors on startup
        Update-Theme -NewThemeColors $Theme_Colors  #Make sure everything is on theme
        Populate-ListBoxWithModels  #list off the models
        $MyForm.ShowDialog()  
        