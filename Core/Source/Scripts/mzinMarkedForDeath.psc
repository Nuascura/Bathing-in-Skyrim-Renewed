Scriptname mzinMarkedForDeath extends activemagiceffect  

import ModEvent
Actor Victim

Event OnEffectStart(Actor Target, Actor Caster)
    If Target.IsDead()
        self.Dispel()
    Else
        Victim = Target
    EndIf
EndEvent

Event OnDeath(Actor akKiller)
    if akKiller && Victim && Victim.GetDistance(akKiller) < 500
        Send(Create("BiS_KillNear_" + akKiller.GetFormID()))
    EndIf
    self.Dispel()
EndEvent