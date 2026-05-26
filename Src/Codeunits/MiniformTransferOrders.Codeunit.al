codeunit 70033 "QIX Miniform Transfer Orders"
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
        TransferHeader: Record "Transfer Header";
        TransferLine: Record "Transfer Line";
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
        ltxtDocNo: Text[60];
        lintCommaPos: Integer;
        lintStartPos: Integer;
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
            lintStartPos := StrLen('Transfer Line: ') + 1;
            ltxtDocNo := CopyStr(ltxtDocNo, lintStartPos, lintCommaPos - lintStartPos);

            RecRef.GetTable(TransferLine);

        end else begin

            RecRef.SetTable(TransferLine);
            ltxtDocNo := TransferLine."Document No.";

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
                        TransferLine.FieldNo("Document No."):
                            begin
                                if TextValue <> '' then begin
                                    TransferLine.Reset;
                                    TransferLine.SetFilter("Document No.", TextValue);
                                    TransferLine.Find('-');
                                    TransferLine.Init;
                                    RecRef.GetTable(TransferLine);

                                    ADCSCommunication.SetRecRef(RecRef);
                                end;
                                if TransferLine."Document No." <> '' then begin
                                    ActiveInputField := 2;
                                end else begin
                                    ActiveInputField := 1;
                                end;
                            end;

                        TransferLine.FieldNo("Item No."):
                            begin
                                if TextValue <> '' then begin
                                    TransferLine.Reset;
                                    TransferLine.SetFilter("Document No.", ltxtDocNo);
                                    TransferLine.SetFilter("Item No.", TextValue);
                                    TransferLine.Find('-');

                                    RecRef.GetTable(TransferLine);

                                    ADCSCommunication.SetRecRef(RecRef);
                                end;
                                if TransferLine."Item No." <> '' then begin
                                    ActiveInputField := 3;
                                end else begin
                                    ActiveInputField := 1;
                                end;

                            end;

                        TransferLine.FieldNo("Qty. to Ship"):
                            begin
                                if TextValue <> '' then begin
                                    Evaluate(TransferLine."Qty. to Ship", TextValue);
                                    TransferLine.Validate("Qty. to Ship");
                                    TransferLine.Modify;
                                end;
                                TransferLine.Init;
                                TransferLine."Line No." := 0;

                                RecRef.GetTable(TransferLine);
                                ADCSCommunication.SetRecRef(RecRef);

                                ActiveInputField := 2;
                            end;

                    end;

                end;
            FuncGroup.KeyDef::Register:
                begin

                    TransferHeader.Get(ltxtDocNo);
                    Register(TransferHeader);
                    ActiveInputField := 1;
                    SendForm(ActiveInputField);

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

        Clear(TransferLine);
        TransferLine.Init;
        RecRef.GetTable(TransferLine);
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

    local procedure Register(TransferHeader: Record "Transfer Header")
    var
        TOPostShip: Codeunit "TransferOrder-Post Shipment";
        TransShptHeader: Record "Transfer Shipment Header";
    begin
        TOPostShip.SetHideValidationDialog(true);
        //UPG2BC140 TOPostShip.axshrHideDialog(TRUE);
        TOPostShip.Run(TransferHeader);
        TransShptHeader."No." := TransferHeader."Last Shipment No.";
        TransShptHeader.SetRecFilter;
        TransShptHeader.PrintRecords(false);

        Remark := 'Posted';
    end;

}

