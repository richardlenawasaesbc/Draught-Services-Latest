table 70022 "QIX Beltek Price Sched. Map."
{
    Caption = 'Beltek Price Schedule Mapping';
    DrillDownPageID = "QIX Beltek Price Sched. Map.";
    LookupPageID = "QIX Beltek Price Sched. Map.";

    fields
    {
        field(5; Type; Option)
        {
            Caption = 'Type';
            OptionCaption = 'Item,Resource';
            OptionMembers = Item,Resource;
        }
        field(10; "Price Group"; Code[20])
        {
            Caption = 'Price Group';
            NotBlank = true;
            TableRelation = IF (Type = CONST(Item)) "Customer Price Group"
            ELSE
            IF (Type = CONST(Resource)) "Resource Group";

            trigger OnValidate()
            var
                lrecCustPriceGroup: Record "Customer Price Group";
            begin
                if lrecCustPriceGroup.Get("Price Group") then
                    Validate(Description, lrecCustPriceGroup.Description)
                else
                    Description := '';
            end;
        }
        field(20; "Route Admin. Price Schedule"; Code[4])
        {
            Caption = 'Route Admin. Price Schedule';
            NotBlank = true;
        }
        field(30; Description; Text[100])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(Key1; Type, "Price Group")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

