table 70021 "QIX Beltek Category Code Map."
{
    Caption = 'Beltek Category Code Mapping';
    DrillDownPageID = "QIX Beltek Category Code Map.";
    LookupPageID = "QIX Beltek Category Code Map.";

    fields
    {
        field(5; Type; Option)
        {
            Caption = 'Type';
            OptionCaption = 'Item,Resource';
            OptionMembers = Item,Resource;
        }
        field(10; "Category Code"; Code[20])
        {
            Caption = 'Category Code';
            NotBlank = true;
            TableRelation = IF (Type = CONST(Item)) "Item Category".Code
            ELSE
            IF (Type = CONST(Resource)) "Resource Group"."No.";
        }
        field(20; "Route Admin. Category Code"; Code[5])
        {
            Caption = 'Route Admin. Category Code';
            NotBlank = true;
        }
    }

    keys
    {
        key(Key1; Type, "Category Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

