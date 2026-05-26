tableextension 50019 "QIX Sales Cr.Memo Header" extends "Sales Cr.Memo Header"
{
    // //CD  Customer Deposits  Add new fields
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added Chain Codes to the table
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added new fields Service Type, Blanket Order No.
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added new field Installation Code, code 10
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXJST00007 - Remote Sales Tax
    //   09/02/04 - Added new field Total Cost ($), flowfield
    // 
    // QIX03.01.04 DQZ 20200909: Add new options 'C','D' to Frequency Field
    fields
    {
        field(50000; "QIX Chain Codes"; Code[20])
        {
            Caption = 'Chain Codes';
            Description = 'AXJST0003';
            Editable = false;
            TableRelation = Customer;
        }
        field(50001; "QIX Service Type"; Option)
        {
            Caption = 'Service Type';
            Description = 'AXJST0004';
            Editable = false;
            OptionCaption = ' ,Prepaid,Regular,COR';
            OptionMembers = " ",Prepaid,Regular,COR;
        }
        field(50002; "QIX Blanket Order No."; Code[20])
        {
            Caption = 'Blanket Order No.';
            Description = 'AXJST0004';
            Editable = false;
        }
        field(50003; "QIX Installation Code"; Code[10])
        {
            Caption = 'Installation Code';
            Description = 'AXJST00020';
            Editable = false;
        }
        field(50004; "QIX Delivery Day"; Integer)
        {
            Caption = 'Delivery Day';
            Description = 'AXJST00022';
            Editable = false;
        }
        field(50005; "QIX Frequency"; Option)
        {
            Caption = 'Frequency';
            Description = 'AXJST00022,QIX03.01.04';
            Editable = false;
            OptionCaption = ' ,A,B,C,D';
            OptionMembers = " ",A,B,C,D;
        }
        field(50006; "QIX Taps"; Integer)
        {
            Caption = 'Taps';
            Description = 'AXJST00022';
            Editable = false;
        }
        field(50007; "QIX No. of Stations/Bars"; Integer)
        {
            Caption = 'No. of Stations/Bars';
            Description = 'AXJST00022';
            Editable = false;
        }
        field(50008; "QIX Access Time"; Time)
        {
            Caption = 'Access Time';
            Description = 'AXJST00022';
            Editable = false;
        }
        field(50100; "QIX Total Cost ($)"; Decimal)
        {
            CalcFormula = Sum("Sales Invoice Line"."QIX Total Cost ($)" WHERE("Document No." = FIELD("No.")));
            Caption = 'Total Cost ($)';
            Description = 'AXJST00007';
            FieldClass = FlowField;
        }
        field(60110; "QIX Deposit Amount"; Decimal)
        {
            CalcFormula = Sum("QIX Deposit Entry"."Remaining Amount" WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Amount';
            Description = 'CD Flow';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60111; "QIX Deposit Amount Applied"; Decimal)
        {
            Caption = 'Deposit Amount Applied';
            Description = 'CD';
        }
        field(60112; "QIX Deposit Entry No."; Integer)
        {
            Caption = 'Deposit Entry No.';
            Description = 'CD TableRelat';
            TableRelation = "QIX Deposit Entry"."Entry No." WHERE("Customer No." = FIELD("Sell-to Customer No."),
                                                                   Closed = const(false));
        }
        field(60113; "QIX Deposit Posting Date"; Date)
        {
            CalcFormula = Lookup("QIX Deposit Entry"."Posting Date" WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Posting Date';
            Description = 'CD Flow';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60114; "QIX Deposit Document No."; Code[20])
        {
            CalcFormula = Lookup("QIX Deposit Entry"."Document No." WHERE("Entry No." = FIELD("QIX Deposit Entry No.")));
            Caption = 'Deposit Document No.';
            Description = 'CD Flow';
            FieldClass = FlowField;
        }
    }
}

