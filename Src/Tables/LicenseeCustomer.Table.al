table 50009 "QIX Licensee Customer"
{
    // DVPLW2017121 - Create new table for Molson website
    // DVPDS20180411 - Changed ID of the table from 50010 to 50009

    Caption = 'Licensee Customer';

    fields
    {
        field(1; "Rep Customer No."; Code[20])
        {
            Caption = 'Rep Customer No.';
            TableRelation = Customer;
        }
        field(3; "Licensee Customer No."; Code[20])
        {
            Caption = 'Licensee Customer No.';
            TableRelation = Customer;
        }
        field(5; "Rep Customer Name"; Text[100])
        {
            CalcFormula = Lookup(Customer.Name WHERE("No." = FIELD("Rep Customer No.")));
            Caption = 'Rep Customer Name';
            FieldClass = FlowField;
        }
        field(7; "Licensee Customer Name"; Text[100])
        {
            CalcFormula = Lookup(Customer.Name WHERE("No." = FIELD("Licensee Customer No.")));
            Caption = 'Licensee Customer Name';
            FieldClass = FlowField;
        }
        field(8; Note; Text[250])
        {
            Caption = 'Note';
        }
    }

    keys
    {
        key(Key1; "Rep Customer No.", "Licensee Customer No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    begin
        /*
        //DVPNTN START
        
        DVPRec.GETTABLE(Rec);
        DVPNTNSynchMgt.SetReference(DVPRec.RECORDID, DVPRec.RECORDID, TABLENAME, 0);
        LicenseeCustomer.SETRANGE ("Rep Customer No." ,"Rep Customer No.");
        LicenseeCustomer.SETFILTER ("Licensee Customer No." ,'<>%1', "Licensee Customer No.");
        IF NOT LicenseeCustomer.FINDFIRST THEN BEGIN
          Customer.GET ("Rep Customer No.");
          Customer."Rep Customer" :=FALSE;
          Customer.MODIFY (TRUE);
        END;
        //DVPNTN End
        */

    end;

    trigger OnInsert()
    begin
        /*
        //DVPNTN START
        Customer.GET ("Rep Customer No.");
        IF NOT Customer."Rep Customer" THEN BEGIN
          Customer."Rep Customer" :=TRUE;
          Customer.MODIFY (TRUE);
        END;
        DVPRec.GETTABLE(Rec);
        DVPNTNSynchMgt.SetReference(DVPRec.RECORDID, DVPRec.RECORDID, TABLENAME, 1);
        //DVPNTN End
        */

    end;

    trigger OnModify()
    begin
        /*
        //DVPNTN START
        {Customer.GET ("Rep Customer No.");
        IF NOT Customer."Rep Customer" THEN
         ERROR (Text10000);}
        Customer.GET ("Rep Customer No.");
        IF NOT Customer."Rep Customer" THEN BEGIN
          Customer."Rep Customer" :=TRUE;
          Customer.MODIFY (TRUE);
        END;
        
        
        DVPRec.GETTABLE(Rec);
        DVPNTNSynchMgt.SetReference(DVPRec.RECORDID, DVPRec.RECORDID, TABLENAME, 1);
        //DVPNTN End
        */

    end;

    trigger OnRename()
    begin
        /*
        //DVPNTN START
        DVPRec.GETTABLE(xRec);
        DVPNTNSynchMgt.SetReference(DVPRec.RECORDID, DVPRec.RECORDID, TABLENAME, 0);
        DVPRec.GETTABLE(Rec);
        DVPNTNSynchMgt.SetReference(DVPRec.RECORDID, DVPRec.RECORDID, TABLENAME, 1);
        
        IF ("Rep Customer No." <>xRec."Rep Customer No.") THEN BEGIN
          Customer.GET ("Rep Customer No.");
          IF NOT Customer."Rep Customer" THEN BEGIN
            Customer."Rep Customer" :=TRUE;
            Customer.MODIFY (TRUE);
          END;
        
          LicenseeCustomer.SETRANGE ("Rep Customer No." ,xRec."Rep Customer No.");
          LicenseeCustomer.SETFILTER ("Licensee Customer No." ,'<>%1', xRec."Licensee Customer No.");
          IF NOT LicenseeCustomer.FINDFIRST THEN BEGIN
            Customer.GET (xRec."Rep Customer No.");
            Customer."Rep Customer" :=FALSE;
            Customer.MODIFY (TRUE);
          END;
        END;
        
        //DVPNTN End
        */

    end;

    var
        Text10000: Label 'Customer must be set as Rep to see Licensees on website.';
}

