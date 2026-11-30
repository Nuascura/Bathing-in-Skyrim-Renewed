Scriptname mzinGetDirtyOverBlood extends activemagiceffect  
{ this script modifies the player's bloodiness }

import ModEvent
import Math
import PO3_Events_AME
import StorageUtil

Keyword Property ActorTypeNPC Auto
GlobalVariable Property GameDaysPassed Auto
GlobalVariable Property DirtinessUpdateInterval Auto
mzinBatheMCMMenu Property Menu Auto
mzinOverlayUtility Property OlUtil Auto
mzinBatheQuest Property BatheQuest Auto

Spell Property MarkedForDeath Auto

Actor DirtyActor
Int DirtyActorFID
Float LocalLastUpdateTime

; ---------- Events ----------

Event OnEffectStart(Actor Target, Actor Caster)
    Utility.Wait(2.5)
    StartBloodCycle(Target)
EndEvent

Event OnHitEx(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
    UnregisterForAllHitEventsEx(self)
    DirtyActor.DoCombatSpellApply(MarkedForDeath, akAggressor)
    RegisterForSingleUpdate(1.0)
EndEvent

Event OnBiS_KillNear()
    UnregisterForAllModEvents()
    If HasStringValue(DirtyActor, "mzin_BloodTexturePrefix")
        OlUtil.UpdateAlpha("Blood", DirtyActor, 1.0, False)
        OlUtil.UpdateTint("Blood", DirtyActor, 0xFFFFFF)
    Else
        OlUtil.BeginOverlay("Blood", DirtyActor, 1.0)
    EndIf
    UpdateDirt()
    RegisterForSingleUpdateGameTime(DirtinessUpdateInterval.GetValue())
    RegisterForModEvent("BiS_KillNear_" + DirtyActorFID, "OnBiS_KillNear")
EndEvent

Event OnUpdate()
    RegisterForHitEventEx(self, ActorTypeNPC)
EndEvent

Event OnUpdateGameTime()
    If HasStringValue(DirtyActor, "mzin_BloodTexturePrefix")
        DecayBlood()
    EndIf
    RegisterForEvents()
    RegisterForSingleUpdateGameTime(DirtinessUpdateInterval.GetValue())
    LocalLastUpdateTime = GameDaysPassed.GetValue()
EndEvent

; ---------- Common Functions ----------

Function RegisterForEvents()
    RegisterForHitEventEx(self, ActorTypeNPC)
    RegisterForModEvent("BiS_KillNear_" + DirtyActorFID, "OnBiS_KillNear")
EndFunction

Function UpdateDirt()
    If BatheQuest.GetActorDirtinessPercent(DirtyActor) > Menu.BloodDirtyMin
        Return
    EndIf
    int targetEvent = Create("BiS_IncreaseActorDirtiness_" + DirtyActorFID)
    PushFloat(targetEvent, Menu.BloodDirtyMin)
    PushFloat(targetEvent, 4.2)
    PushFloat(targetEvent, 0.0)
    PushBool(targetEvent, false)
    PushBool(targetEvent, true)
    Send(targetEvent)
EndFunction

; ---------- Core Utilities ----------

Function StartBloodCycle(Actor Target)
    DirtyActor = Target
    DirtyActorFID = Target.GetFormID()

    Float LastUpdate = GetFloatValue(DirtyActor, "BiS_LastUpdate", -100.0)
	Float CurrentGameTime = GameDaysPassed.GetValue()
	If LastUpdate == -100.0
		LocalLastUpdateTime = CurrentGameTime
		RegisterForSingleUpdateGameTime(1.0)
	Else
		LocalLastUpdateTime = LastUpdate
		Float UpdateIntervalInGameTime = (DirtinessUpdateInterval.GetValue() / 24)
		If CurrentGameTime > LocalLastUpdateTime + UpdateIntervalInGameTime
			RegisterForSingleUpdate(0.1)
		Else
			RegisterForSingleUpdateGameTime(UpdateIntervalInGameTime - (CurrentGameTime - LocalLastUpdateTime))
		EndIf
	EndIf

    RegisterForEvents()
EndFunction

Function DecayBlood()
    Int currentTint = OlUtil.GetTintOverride("Blood", DirtyActor)
    If !currentTint
        Return
    EndIf

    Float HoursPassed = (GameDaysPassed.GetValue() - LocalLastUpdateTime) * 24
    Float DecayPercent = pow(Menu.BloodDecayPerHour, HoursPassed)

    PapyrusUtil.ClampFloat(DecayPercent, 0.0, 1.0)
    
    Int r = (LogicalAnd((currentTint / 0x10000) as int, 0xFF) * DecayPercent) as int
    Int g = (LogicalAnd((currentTint / 0x100) as int, 0xFF) * DecayPercent) as int
    Int b = (LogicalAnd(currentTint, 0xFF) * DecayPercent) as int
    
    OlUtil.UpdateTint("Blood", DirtyActor, (r * 0x10000) + (g * 0x100) + b)
EndFunction