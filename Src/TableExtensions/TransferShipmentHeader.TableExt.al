tableextension 50028 "QIX Transfer Shipment Header" extends "Transfer Shipment Header"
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
    }
}

