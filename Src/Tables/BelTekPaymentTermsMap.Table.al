table 70016 "QIX BelTek Payment Terms Map."
{
    Caption = 'Route Admin. Payment Terms Mapping';
    DrillDownPageID = "QIX BelTek Payment Terms Map.";
    LookupPageID = "QIX BelTek Payment Terms Map.";

    fields
    {
        field(10; "Route Administrator Terms Code"; Code[3])
        {
            Caption = 'Route Administrator Terms Code';
            NotBlank = true;
        }
        field(20; "Payment Terms Code"; Code[10])
        {
            Caption = 'Payment Terms Code';
            NotBlank = true;
            TableRelation = "Payment Terms";

            trigger OnValidate()
            begin
                if grecPaymentTerms.Get("Payment Terms Code") then
                    Validate(Description, grecPaymentTerms.Description);
            end;
        }
        field(30; Description; Text[30])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(Key1; "Payment Terms Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
        grecPaymentTerms: Record "Payment Terms";
}

