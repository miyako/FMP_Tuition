//%attributes = {"invisible":true}
// Material selected in the 教材購入 dialog (or Null)
#DECLARE() : cs.MaterialsEntity
If (Num(Form.ddMaterial.index)<0)
	return Null
End if
return ds.Materials.get(Form.materialIds[Form.ddMaterial.index])
