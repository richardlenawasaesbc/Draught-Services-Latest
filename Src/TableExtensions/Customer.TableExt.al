tableextension 50003 "QIX Customer" extends Customer
{
    // //CD  Add new flow field for deposit Balance ($)
    //       Add Report 14004495 to the Report(Document) menu list - Cust. Statement for CD
    //       Add Report 14004494 to the Report menu list - Age Schedule for CD
    // 
    // AXJST00003 - Customer Master
    //   08/31/04 - Added new fields Alternate Salesperson, Customer Type, Property Type, Seasonal and Chain Codes
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added new field Service Type
    // 
    // AXVBDS0007 -
    //   20041103 - Option String of the Customer Type field changed
    //              from  ,Home,Dealer,Agent,Brewery,Service Rep
    //              to  ,LIC,Brewery,Dealer,Chain,Home
    // 
    // AX00014JST - Routine to flag account to Cash Only
    //   20060519 - Added new field 50006 Cash Only, boolan
    //            - Added new key Cash Only
    // 
    // AX00031LEL   - Handheld Integration
    //   2007/06/20 - Added new field 23025975 Processed (Boolean)
    //              - Added new key: Processed
    //              - Add code to change Processed to FALSE if record is modified
    //   2007/07/26 - Added code to record the deletion of a record so that this could
    //                be communicated to Beltek
    // 
    // QIX-001607 - 20151207CST: add field "License No."
    fields
    {
        field(50000; "QIX Alternate Salesperson Code"; Code[20])
        {
            Caption = 'Alternate Salesperson Code';
            Description = 'AXJST00003';
            TableRelation = "Salesperson/Purchaser";
        }
        field(50001; "QIX Customer Type"; Option)
        {
            Caption = 'Customer Type';
            Description = 'AXJST00003';
            OptionCaption = ' ,LIC,Brewery,Dealer,Chain,Home';
            OptionMembers = " ",LIC,Brewery,Dealer,Chain,Home;
        }
        field(50002; "QIX Property Type"; Option)
        {
            Caption = 'Property Type';
            Description = 'AXJST00003';
            OptionCaption = ' ,Real,Personal';
            OptionMembers = " ",Real,Personal;
        }
        field(50003; "QIX Seasonal"; Option)
        {
            Caption = 'Seasonal';
            Description = 'AXJST00003';
            OptionCaption = ' ,May-Oct,Nov-Apr,Jan-Dec';
            OptionMembers = " ","May-Oct","Nov-Apr","Jan-Dec";
        }
        field(50004; "QIX Chain Codes"; Code[20])
        {
            Caption = 'Chain Codes';
            Description = 'AXJST00003';
            TableRelation = Customer;
        }
        field(50005; "QIX Service Type"; Option)
        {
            Caption = 'Service Type';
            Description = 'AXJST00004';
            OptionCaption = ' ,Prepaid,Regular,COR';
            OptionMembers = " ",Prepaid,Regular,COR;
        }
        field(50006; "QIX Cash Only"; Boolean)
        {
            Caption = 'Cash Only';
            Description = 'AX00014JST';
        }
        field(50101; "QIX License No."; Code[20])
        {
            Caption = 'License No.';
            Description = 'QIX-001607CST';
        }
        field(50102; "QIX Brewery Rep No."; Code[20])
        {
            Caption = 'Brewery Rep No.';
            Description = 'QIX-001605CST';
        }
        field(60040; "QIX Deposit Balance ($)"; Decimal)
        {
            CalcFormula = Sum("QIX Deposit Entry"."Remaining Amount" WHERE("Customer No." = FIELD("No."),
                                                                            "Shortcut Dimension 1 Code" = FIELD("Global Dimension 1 Filter"),
                                                                            "Shortcut Dimension 2 Code" = FIELD("Global Dimension 2 Filter"),
                                                                            "Posting Date" = FIELD("Date Filter")));
            Caption = 'Deposit Balance ($)';
            DecimalPlaces = 2 : 2;
            Description = 'Flow';
            Editable = false;
            FieldClass = FlowField;
        }
        field(70015; "QIX Processed"; Boolean)
        {
            Caption = 'Processed';
            Description = 'AX00031LEL';
        }
        field(70016; "QIX Brewery Rep"; Boolean)
        {
            Caption = 'Brewery Rep';
            Description = 'AX00031LEL';
        }
        //QIX WO0557006 
        field(50201; "QIX Frequency"; Option)
        {
            Caption = 'Frequency';
            OptionCaption = ' ,A,B,C,D';
            OptionMembers = " ",A,B,C,D;
        }
        field(50202; "QIX Taps"; Integer)
        {
            Caption = 'Taps';
        }
        field(50203; "QIX No. of Stations/Bars"; Integer)
        {
            Caption = 'No. of Stations/Bars';
        }
        field(50204; "QIX Day No."; Integer)
        {
            Caption = 'Day No.';
        }
        field(50205; "QIX Call No."; Integer)
        {
            Caption = 'Call No.';
        }
        //QIX WO0557006 
    }
    keys
    {
        key(QIX1; "QIX Cash Only")
        {
        }
        key(QIX2; "QIX Processed")
        {
        }
    }

    trigger OnDelete()
    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
    begin
        //<AXLEL>
        //Need to record this in the BelTekDeletedObjects table
        lrecBeltekDeleted."Table ID" := DATABASE::Customer;
        lrecBeltekDeleted."No." := "No.";
        if not lrecBeltekDeleted.Insert then;
        //</AXLEL>
    end;


    trigger OnModify()
    begin
        //<AX00031LEL>
        "QIX Processed" := false;
        //</AX00031LEL>
    end;

    procedure axjstSetCashOnly(var precCustomer: Record Customer)
    var
        lblnFoundOld: Boolean;
        lrecCLE: Record "Cust. Ledger Entry";
        ldecRemAmt: Decimal;
    begin
        lblnFoundOld := false;
        Clear(ldecRemAmt);
        lrecCLE.Reset;
        lrecCLE.SetCurrentKey("Customer No.", Open);
        lrecCLE.SetRange("Customer No.", precCustomer."No.");
        lrecCLE.SetRange(Open, true);
        if lrecCLE.Find('-') then begin
            repeat
                if Today - lrecCLE."Due Date" >= 60 then begin
                    //sum up all remaining amounts
                    lrecCLE.CalcFields("Remaining Amt. (LCY)");
                    ldecRemAmt := ldecRemAmt + lrecCLE."Remaining Amt. (LCY)";
                end;
                if ldecRemAmt > 0 then
                    lblnFoundOld := true;
            until lrecCLE.Next = 0;
        end else begin
            lblnFoundOld := false;
        end;

        if lblnFoundOld then begin
            precCustomer."QIX Cash Only" := true;
            //precCustomer.MODIFY;
        end else begin
            precCustomer."QIX Cash Only" := false;
            //precCustomer.MODIFY;
        end;
    end;

    var
        lrecBeltekDeleted: Record "QIX BelTek Deleted Objects";
}

