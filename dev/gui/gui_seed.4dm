//%attributes = {"invisible":true}
// tool4d: creates the seeded data file the GUI captures open
ON ERR CALL("dump_on_err"; ek local)
LOG EVENT(Into system standard outputs; "seeded "+String(SeedData(True))+" students="+String(ds.Students.all().length)+Char(Line feed))
QUIT 4D
