tableextension 50009 "QIX Inventory Setup" extends "Inventory Setup"
{
    // AX00036SHR
    //   20071022 - Added new field:
    //              50000 ADCS Journal Template Name
    fields
    {
        field(50000; "QIX ADCS Journal Template Name"; Code[10])
        {
            Caption = 'ADCS Journal Template Name';
            TableRelation = "Item Journal Template";
        }
    }
}

