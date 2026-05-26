table 95601 "QIX Object Reservations Hist."
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    //                              Field "Used By" code 20 changed to code 50 and TableRelation changed to User."User name"

    Caption = 'Object Reservations';
    DataPerCompany = false;
    LookupPageID = "QIX Object Reservations";

    fields
    {
        field(5; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
        }
        field(10; Type; Option)
        {
            Caption = 'Type';
            InitValue = "Table";
            OptionCaption = ' ,Table,Form,Report,Dataport,Codeunit';
            OptionMembers = " ","Table",Form,"Report",Dataport,"Codeunit";
        }
        field(20; ID; Integer)
        {
            Caption = 'ID';
            TableRelation = Object.ID WHERE(Type = FIELD(Type));
        }
        field(30; "In Use"; Boolean)
        {
            Caption = 'In Use';
            Editable = false;
        }
        field(40; Name; Text[30])
        {
            CalcFormula = Lookup(Object.Name WHERE(Type = FIELD(Type),
                                                    ID = FIELD(ID)));
            Caption = 'Name';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60; "Used By"; Code[50])
        {
            Caption = 'Used By';
            Editable = false;
            TableRelation = User."User Name";
        }
        field(70; "Start Date/Time"; Text[30])
        {
            Caption = 'Start Date/Time';
            Editable = false;
        }
        field(80; "End Date/Time"; Text[30])
        {
            Caption = 'End Date/Time';
            Editable = false;
        }
        field(90; Changes; Text[250])
        {
            Caption = 'Changes';
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
        key(Key2; "In Use", "Used By", Type, ID)
        {
        }
    }

    fieldgroups
    {
    }

    trigger OnInsert()
    var
        lrecObjRes: Record "QIX Object Reservations";
    begin
    end;
}

