//%attributes = {"invisible":true}
// Object-based dropdown data {values; index} selecting $current (index -1 when absent)
#DECLARE($values : Collection; $current : Variant) : Object

var $index : Integer

$index:=($current=Null) ? -1 : $values.indexOf($current)
return {values: $values; index: $index; currentValue: ($index>=0) ? $values[$index] : ""}
