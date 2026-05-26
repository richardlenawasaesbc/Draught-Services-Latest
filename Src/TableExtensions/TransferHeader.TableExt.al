tableextension 50027 "QIX Transfer Header" extends "Transfer Header"
{
    // AXJST00014 - Transfer Order Requirements
    //   08/31/04 - Added new fields Picked By, Picked Date
    fields
    {
        field(50000; "QIX Picked By"; Code[20])
        {
            Caption = 'Picked By';
            Description = 'AXJST00014';
            TableRelation = "QIX Picker";
        }
        field(50001; "QIX Picked Date"; Date)
        {
            Caption = 'Picked Date';
            Description = 'AXJST00014';
        }
        field(70015; "QIX Beltek PO Number"; Code[20])
        {
            Caption = 'Beltek PO Number';
        }
    }

    trigger OnInsert()
    begin
        //<AXJST00014>
        "QIX Picked Date" := Today;
        //</AXJST00014>
    end;
}

