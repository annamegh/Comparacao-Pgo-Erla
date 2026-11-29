package criticalsection

import (
	"fmt"
	"github.com/UBC-NSS/pgo/distsys"
	"github.com/UBC-NSS/pgo/distsys/tla"
)

var _ = new(fmt.Stringer) // unconditionally prevent go compiler from reporting unused fmt import
var _ = distsys.ErrDone
var _ = tla.TLAValue{} // same, for tla

func P_ID(iface distsys.ArchetypeInterface) tla.TLAValue {
	return tla.MakeTLANumber(1)
}
func Q_ID(iface distsys.ArchetypeInterface) tla.TLAValue {
	return tla.MakeTLANumber(2)
}

var procTable = distsys.MakeMPCalProcTable()

var jumpTable = distsys.MakeMPCalJumpTable(
	distsys.MPCalCriticalSection{
		Name: "Node.loop",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			if tla.TLA_TRUE.AsBool() {
				return iface.Goto("Node.ncs0")
			} else {
				return iface.Goto("Node.Done")
			}
			// no statements
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.ncs0",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			isEndless := iface.RequireArchetypeResource("Node.isEndless")
			var xRead = tla.MakeTLASet(tla.MakeTLANumber(0), tla.MakeTLANumber(1))
			if xRead.AsSet().Len() == 0 {
				return distsys.ErrCriticalSectionAborted
			}
			var x tla.TLAValue = xRead.SelectElement(iface.NextFairnessCounter("Node.ncs0.0", uint(xRead.AsSet().Len())))
			_ = x
			err = iface.Write(isEndless, []tla.TLAValue{}, x)
			if err != nil {
				return err
			}
			return iface.Goto("Node.ncs1")
			// no statements
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.ncs1",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			isEndless0 := iface.RequireArchetypeResource("Node.isEndless")
			var condition tla.TLAValue
			condition, err = iface.Read(isEndless0, []tla.TLAValue{})
			if err != nil {
				return err
			}
			if tla.TLA_EqualsSymbol(condition, tla.MakeTLANumber(1)).AsBool() {
				return iface.Goto("Node.ncs2")
			} else {
				return iface.Goto("Node.enter")
			}
			// no statements
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.ncs2",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			if tla.TLA_TRUE.AsBool() {
				return iface.Goto("Node.ncs3")
			} else {
				return iface.Goto("Node.enter")
			}
			// no statements
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.ncs3",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			// skip
			return iface.Goto("Node.ncs2")
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.enter",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			turn, err := iface.RequireArchetypeResourceRef("Node.turn")
			if err != nil {
				return err
			}
			myId := iface.RequireArchetypeResource("Node.myId")
			var condition0 tla.TLAValue
			condition0, err = iface.Read(turn, []tla.TLAValue{})
			if err != nil {
				return err
			}
			var condition1 tla.TLAValue
			condition1, err = iface.Read(myId, []tla.TLAValue{})
			if err != nil {
				return err
			}
			if !tla.TLA_EqualsSymbol(condition0, condition1).AsBool() {
				return distsys.ErrCriticalSectionAborted
			}
			return iface.Goto("Node.cs")
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.cs",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			// skip
			return iface.Goto("Node.exit")
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.exit",
		Body: func(iface distsys.ArchetypeInterface) error {
			var err error
			_ = err
			turn0, err := iface.RequireArchetypeResourceRef("Node.turn")
			if err != nil {
				return err
			}
			peerId := iface.RequireArchetypeResource("Node.peerId")
			var exprRead tla.TLAValue
			exprRead, err = iface.Read(peerId, []tla.TLAValue{})
			if err != nil {
				return err
			}
			err = iface.Write(turn0, []tla.TLAValue{}, exprRead)
			if err != nil {
				return err
			}
			return iface.Goto("Node.loop")
		},
	},
	distsys.MPCalCriticalSection{
		Name: "Node.Done",
		Body: func(distsys.ArchetypeInterface) error {
			return distsys.ErrDone
		},
	},
)

var Node = distsys.MPCalArchetype{
	Name:              "Node",
	Label:             "Node.loop",
	RequiredRefParams: []string{"Node.turn"},
	RequiredValParams: []string{"Node.myId", "Node.peerId"},
	JumpTable:         jumpTable,
	ProcTable:         procTable,
	PreAmble: func(iface distsys.ArchetypeInterface) {
		iface.EnsureArchetypeResourceLocal("Node.isEndless", tla.TLAValue{})
	},
}
