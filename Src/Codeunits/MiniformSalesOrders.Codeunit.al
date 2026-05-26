codeunit 70032 "QIX Miniform Sales Orders"
{
    // QIX01.01.01 03/06/15 1CF_MBE Upgrade to NAV2015
    //                   XMLDOMMgmt codeunit changed to XMLDOMMgt codeunit 6224 "XML DOM Management"
    //                   MiniformMgmt.Initialize parameters changed
    //                     OnRun
    //                   ADCSCommunication.EncodeMiniForm parameters changed
    //                     LOCAL SendForm

    TableNo = "Miniform Header";

    trigger OnRun()
    var
        MiniformMgmt: Codeunit "Miniform Management";
    begin
        //>> QIX01.01.01_MBE Start
        //MiniformMgmt.Initialize(MiniformHeader,Rec,DOMxmlin,ReturnedNode,RootNode,XMLDOMMgmt,ADCSCommunication,LoginID,CurrentCode,
        //StackCode,LocationFilter);
        MiniformMgmt.Initialize(
          MiniformHeader, Rec, DOMxmlin, ReturnedNode,
          RootNode, XMLDOMMgt, ADCSCommunication, ADCSUserId,
          CurrentCode, StackCode, WhseEmpId, LocationFilter);
        //<< QIX01.01.01_MBE End

        if Code <> CurrentCode then
            PrepareData
        else
            ProcessInput;

        Clear(DOMxmlin);
    end;

    var
        Text000: Label 'Function not Found';
        MiniformHeader: Record "Miniform Header";
        SalesLine: Record "Sales Line";
        DOMxmlin: DotNet XmlDocument;
        ReturnedNode: DotNet XmlNode;
        RootNode: DotNet XmlNode;
        XMLDOMMgt: Codeunit "XML DOM Management";
        ADCSCommunication: Codeunit "ADCS Communication";
        ADCSNasStartup: Codeunit "ADCS Management";
        LoginID: Text[250];
        Remark: Text[250];
        LocationFilter: Text[250];
        Text004: Label 'Invalid %1.';
        Text006: Label 'No input Node found';
        Text007: Label 'Record not found';
        Text008: Label 'End of Document';
        Text009: Label 'Qty. does not match';
        CurrentCode: Text[250];
        StackCode: Text[250];
        ActiveInputField: Integer;
        Text012: Label 'No Lines available';
        RecRef: RecordRef;
        ADCSUserId: Text[250];
        WhseEmpId: Text[250];

    local procedure ProcessInput()
    var
        TableNo: Integer;
        RecordId: RecordID;
        FldNo: Integer;
        FuncGroup: Record "Miniform Function Group";
        TextValue: Text[250];
        ltxtDocNo: Text[150];
        lintCommaPos: Integer;
        lintStartPos: Integer;
        lintEndPos: Integer;
        ltxtFilters: Text[150];
    begin
        if XMLDOMMgt.FindNode(RootNode, 'Header/Input', ReturnedNode) then
            //>> QIX01.01.01_MBE Start
            //TextValue := ReturnedNode.text
            TextValue := ReturnedNode.InnerText
        //<< QIX01.01.01_MBE End
        else
            Error(Text006);

        Evaluate(TableNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'TableNo'));    // Key1 = TableNo
        RecRef.Open(TableNo);
        Evaluate(RecordId, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'RecordID'));   // Key2 = RecordID

        if not RecRef.Get(RecordId) then begin
            // parse the filters out of the RecordId pk
            ltxtDocNo := Format(RecordId);
            lintCommaPos := StrPos(ltxtDocNo, ',');
            ltxtDocNo := CopyStr(ltxtDocNo, lintCommaPos + 1);
            lintEndPos := StrPos(ltxtDocNo, ',');
            ltxtDocNo := CopyStr(ltxtDocNo, 1, lintEndPos - 1);
            Message('%1', ltxtDocNo);
        end else begin
            RecRef.SetTable(SalesLine);
            ltxtDocNo := SalesLine."Document No.";
        end;

        ADCSCommunication.SetRecRef(RecRef);
        FuncGroup.KeyDef := ADCSCommunication.GetFunctionKey(MiniformHeader.Code, TextValue);

        case FuncGroup.KeyDef of
            FuncGroup.KeyDef::Esc:
                ADCSCommunication.RunPreviousMiniform(DOMxmlin);

            FuncGroup.KeyDef::Input:
                begin
                    Evaluate(FldNo, ADCSCommunication.GetNodeAttribute(ReturnedNode, 'FieldID'));

                    case FldNo of
                        SalesLine.FieldNo("Document No."):
                            begin
                                if TextValue <> '' then begin
                                    SalesLine.Reset;
                                    SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
                                    SalesLine.SetFilter("Document No.", TextValue);
                                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                                    SalesLine.Find('-');
                                    SalesLine.Init;
                                    RecRef.GetTable(SalesLine);
                                    ADCSCommunication.SetRecRef(RecRef);
                                end;
                                if SalesLine."Document No." <> '' then begin
                                    ActiveInputField := 2;
                                end else begin
                                    ActiveInputField := 1;
                                end;
                            end;

                        SalesLine.FieldNo("No."):
                            begin
                                if TextValue <> '' then begin
                                    SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
                                    //SalesLine.SETFILTER("Document No.",SalesLine."Document No.");
                                    SalesLine.SetFilter("Document No.", ltxtDocNo);
                                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                                    SalesLine.SetFilter("No.", TextValue);
                                    SalesLine.Find('-');
                                    RecRef.GetTable(SalesLine);
                                    ADCSCommunication.SetRecRef(RecRef);
                                end;
                                if SalesLine."No." <> '' then begin
                                    ActiveInputField := 3;
                                end else begin
                                    ActiveInputField := 1;
                                end;
                            end;
                        SalesLine.FieldNo("Qty. to Ship"):
                            begin
                                if TextValue <> '' then begin
                                    Evaluate(SalesLine."Qty. to Ship", TextValue);
                                    SalesLine.Validate("Qty. to Ship");
                                    SalesLine.Modify;
                                end;
                                SalesLine.Init;
                                SalesLine."No." := '';
                                SalesLine."Line No." := 0;
                                RecRef.GetTable(SalesLine);
                                ADCSCommunication.SetRecRef(RecRef);
                                ActiveInputField := 2;
                            end;
                    end;
                end;
        end;

        if not (FuncGroup.KeyDef in [FuncGroup.KeyDef::Esc, FuncGroup.KeyDef::Register]) then
            SendForm(ActiveInputField);
    end;

    local procedure PrepareData()
    var
        TableNo: Integer;
        RecordId: RecordID;
        ItemJournalBatch: Record "Item Journal Batch";
        lrecItemJournalLine: Record "Item Journal Line";
    begin
        XMLDOMMgt.FindNode(RootNode, 'Header/Input', ReturnedNode);

        Clear(SalesLine);
        SalesLine.Init;

        RecRef.GetTable(SalesLine);
        ADCSCommunication.SetRecRef(RecRef);
        ActiveInputField := 1;

        SendForm(ActiveInputField);
    end;

    local procedure SendForm(InputField: Integer)
    begin
        // Prepare Miniform
        //>> QIX01.01.01_MBE Start
        //ADCSCommunication.EncodeMiniForm(MiniformHeader,StackCode,DOMxmlin,InputField,Remark,LoginID);
        ADCSCommunication.EncodeMiniForm(MiniformHeader, StackCode, DOMxmlin, InputField, Remark, ADCSUserId);
        //<< QIX01.01.01_MBE End
        ADCSCommunication.GetReturnXML(DOMxmlin);
        ADCSNasStartup.SendXMLReply(DOMxmlin);
    end;

}

