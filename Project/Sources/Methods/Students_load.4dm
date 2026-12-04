//%attributes = {"invisible":true}
// On Load of Students
Form.search:=""
Form.ddStatus:=DD_make(["すべて"; "在籍"; "退会"]; "在籍")
Form.ddCourse:=DD_make(["すべて"].concat(ds.Courses.all().orderBy("legacyId asc").name); "すべて")
Form.ddPayment:=DD_make(["すべて"].concat(App_lists("paymentMethods")); "すべて")
Students_apply
