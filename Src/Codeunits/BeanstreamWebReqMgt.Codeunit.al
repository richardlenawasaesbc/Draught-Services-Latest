codeunit 70008 "QIX Beanstream Web Req. Mgt."
{
    // 20160531 QIX-001608 AKB: New Codeunit for processing Beanstream Pre-Authorized CC Payment Completion
    // QIX03.01.02 THE 20181024 Force .NET 4.0 to reference .NET 4.5 support TLS1.2


    trigger OnRun()
    begin
        CheckGlobals;
        SendRequestToWebService(GlobalRequestBodyInStream, GlobalURL, GlobalUsername, GlobalPassword);
    end;

    var
        BodyPathTxt: Label '/soap:Envelope/soap:Body', Locked = true;
        ContentTypeTxt: Label 'text/xml; charset=utf-8', Locked = true;
        FaultStringXmlPathTxt: Label '/soap:Envelope/soap:Body/soap:Fault/faultstring', Locked = true;
        NoRequestBodyErr: Label 'The request body is not set.';
        NoServiceAddressErr: Label 'The web service URI is not set.';
        ExpectedResponseNotReceivedErr: Label 'The expected data was not received from the web service.';
        SecurityUtilityNamespaceTxt: Label 'http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd', Locked = true;
        SecurityExtensionNamespaceTxt: Label 'http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd', Locked = true;
        UsernameTokenNamepsaceTxt: Label 'http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordText', Locked = true;
        TempDebugLogTempBlob: Codeunit "Temp Blob";
        ResponseBodyTempBlob: Codeunit "Temp Blob";
        Trace: Codeunit Trace;
        GlobalRequestBodyInStream: InStream;
        HttpWebResponse: DotNet HttpWebResponse;
        GlobalPassword: Text;
        GlobalURL: Text;
        GlobalUsername: Text;
        TraceLogEnabled: Boolean;
        GlobalTimeout: Integer;
        InvalidUrlErr: Label 'The URL is not valid.';
        ConnectionErr: Label 'Connection to the remote service could not be established.\\';
        InternalErr: Label 'The remote service has returned the following error message:\\';
        NonSecureUrlErr: Label 'The URL is not secure.';
        ServiceURLTxt: Label '\\Service URL: %1.';
        GlobalSkipCheckHttps: Boolean;
        GlobalProgressDialogEnabled: Boolean;
        ProcessingWindowMsg: Label 'Please wait while the server is processing your request.\This may take several minutes.';
        SchemaMimeTxt: Label 'http://schemas.xmlsoap.org/wsdl/mime/';
        SchemaEncodingTxt: Label 'http://schemas.xmlsoap.org/soap/encoding/';
        SchemaTextMatchingTxt: Label 'http://microsoft.com/wsdl/mime/textMatching/';
        SoapNamespaceTxt: Label 'http://schemas.xmlsoap.org/soap/envelope/', Locked = true;
        SoapEnvelopeTxt: Label 'http://www.w3.org/2003/05/soap-envelope';
        SchemaNamespaceTxt: Label 'http://www.w3.org/2001/XMLSchema', Locked = true;
        SchemaInstanceNamespaceTxt: Label 'http://www.w3.org/2001/XMLSchema-instance', Locked = true;
        TemporaryNamespaceTxt: Label 'http://www.beanstream.com/';
        SchemaSoapTxt: Label 'http://schemas.xmlsoap.org/wsdl/soap/';
        SchemaHttpTxt: Label 'http://schemas.xmlsoap.org/wsdl/http/';
        SchemaSoap12Txt: Label 'http://schemas.xmlsoap.org/wsdl/soap12/';
        SchemaWSDLTxt: Label 'http://schemas.xmlsoap.org/wsdl/';
        ServicePointManager: DotNet ServicePointManager;

    local procedure SendRequestToWebService(BodyContentInStream: InStream; URI: Text; Username: Text; Password: Text)
    var
        HttpWebRequest: DotNet HttpWebRequest;
        ResponseInStream: InStream;
    begin
        BuildWebRequest(URI, HttpWebRequest);
        CreateSoapRequest(HttpWebRequest.GetRequestStream, BodyContentInStream, Username, Password);
        GetWebResponse(HttpWebRequest, ResponseInStream);
        ExtractContentFromResponse(ResponseInStream, ResponseBodyTempBlob);
    end;

    local procedure BuildWebRequest(ServiceUrl: Text; var HttpWebRequest: DotNet HttpWebRequest)
    begin
        //<QIX03.01.02 THE>
        ServicePointManager.SecurityProtocol := 3072;
        //</QIX03.01.02 THE>
        HttpWebRequest := HttpWebRequest.Create(ServiceUrl);
        HttpWebRequest.Method := 'POST';
        HttpWebRequest.KeepAlive := true;
        HttpWebRequest.AllowAutoRedirect := true;
        HttpWebRequest.UseDefaultCredentials := true;
        HttpWebRequest.ContentType := ContentTypeTxt;
        HttpWebRequest.Headers.Add('SOAPAction', 'http://www.beanstream.com/TransactionProcess');
        if GlobalTimeout <= 0 then
            GlobalTimeout := 600000;
        HttpWebRequest.Timeout := GlobalTimeout;
    end;

    local procedure GetWebResponse(var HttpWebRequest: DotNet HttpWebRequest; var ResponseInStream: InStream)
    var
        ProcessingWindow: Dialog;
    begin
        if GlobalProgressDialogEnabled then
            ProcessingWindow.Open(ProcessingWindowMsg);
        ClearLastError;
        HttpWebResponse := HttpWebRequest.GetResponse;
        ResponseInStream := HttpWebResponse.GetResponseStream;
        if GlobalProgressDialogEnabled then
            ProcessingWindow.Close;
    end;

    local procedure CreateSoapRequest(RequestOutStream: OutStream; BodyContentInStream: InStream; Username: Text; Password: Text)
    var
        XmlDoc: DotNet XmlDocument;
        BodyXmlNode: DotNet XmlNode;
    begin
        CreateEnvelope(XmlDoc, BodyXmlNode, Username, Password);
        AddBodyToEnvelope(BodyXmlNode, BodyContentInStream);
        XmlDoc.Save(RequestOutStream);
        TraceLogXmlDocToTempFile(XmlDoc, 'FullRequest');
    end;

    local procedure CreateEnvelope(var XmlDoc: DotNet XmlDocument; var BodyXmlNode: DotNet XmlNode; Username: Text; Password: Text)
    var
        XMLDOMMgt: Codeunit "XML DOM Management";
        EnvelopeXmlNode: DotNet XmlNode;
        HeaderXmlNode: DotNet XmlNode;
        SecurityXmlNode: DotNet XmlNode;
        UsernameTokenXmlNode: DotNet XmlNode;
        TempXmlNode: DotNet XmlNode;
        PasswordXmlNode: DotNet XmlNode;
    begin
        XmlDoc := XmlDoc.XmlDocument;
        with XMLDOMMgt do begin
            AddRootElementWithPrefix(XmlDoc, 'Envelope', 'SOAP-ENV', SoapNamespaceTxt, EnvelopeXmlNode);

            /*
            AddAttribute(EnvelopeXmlNode,'xmlns:SOAP-ENV',SoapEnvelopeTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:soap',SchemaSoapTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:tm',SchemaTextMatchingTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:soapenc',SchemaEncodingTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:mime',SchemaMimeTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:tns',TemporaryNamespaceTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:s',SchemaNamespaceTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:soap12',SchemaSoap12Txt);
            AddAttribute(EnvelopeXmlNode,'xmlns:http',SchemaHttpTxt);
            AddAttribute(EnvelopeXmlNode,'xmlns:wsdl',SchemaWSDLTxt);
            */

            AddAttribute(EnvelopeXmlNode, 'xmlns:xsi', SchemaInstanceNamespaceTxt);
            AddAttribute(EnvelopeXmlNode, 'xmlns:xsd', SchemaNamespaceTxt);

            AddDeclaration(XmlDoc, '1.0', 'utf-8', 'no');

            AddElementWithPrefix(EnvelopeXmlNode, 'Body', '', 'SOAP-ENV', SoapNamespaceTxt, BodyXmlNode);
        end;

    end;

    local procedure CreateUUID(): Text
    begin
        exit('uuid-' + DelChr(LowerCase(Format(CreateGuid)), '=', '{}'));
    end;

    local procedure AddBodyToEnvelope(var BodyXmlNode: DotNet XmlNode; BodyInStream: InStream)
    var
        BodyContentXmlDoc: DotNet XmlDocument;
    begin
        BodyContentXmlDoc := BodyContentXmlDoc.XmlDocument;
        BodyContentXmlDoc.Load(BodyInStream);
        TraceLogXmlDocToTempFile(BodyContentXmlDoc, 'RequestBodyContent');

        BodyXmlNode.AppendChild(BodyXmlNode.OwnerDocument.ImportNode(BodyContentXmlDoc.DocumentElement, true));
    end;

    local procedure ExtractContentFromResponse(ResponseInStream: InStream; var BodyTempBlob: Codeunit "Temp Blob")
    var
        XMLDOMMgt: Codeunit "XML DOM Management";
        ResponseXmlDoc: DotNet XmlDocument;
        ResponseBodyXMLDoc: DotNet XmlDocument;
        ResponseBodyXmlNode: DotNet XmlNode;
        BodyOutStream: OutStream;
        Found: Boolean;
    begin
        TraceLogStreamToTempFile(ResponseInStream, 'FullResponse', TempDebugLogTempBlob);
        ResponseXmlDoc := ResponseXmlDoc.XmlDocument;
        ResponseXmlDoc.Load(ResponseInStream);

        Found := XMLDOMMgt.FindNodeWithNamespace(ResponseXmlDoc.DocumentElement, BodyPathTxt, 'soap', SoapNamespaceTxt, ResponseBodyXmlNode);
        if not Found then
            Error(ExpectedResponseNotReceivedErr);

        ResponseBodyXMLDoc := ResponseBodyXMLDoc.XmlDocument;
        ResponseBodyXMLDoc.AppendChild(ResponseBodyXMLDoc.ImportNode(ResponseBodyXmlNode.FirstChild, true));

        BodyTempBlob.CreateOutStream(BodyOutStream);
        ResponseBodyXMLDoc.Save(BodyOutStream);
        TraceLogXmlDocToTempFile(ResponseBodyXMLDoc, 'ResponseBodyContent');
    end;

    procedure GetResponseContent(var ResponseBodyInStream: InStream)
    begin
        ResponseBodyTempBlob.CreateInStream(ResponseBodyInStream);
    end;

    procedure ProcessFaultResponse(SupportInfo: Text)
    var
        XMLDOMMgt: Codeunit "XML DOM Management";
        DotNetExceptionHandler: Codeunit "DotNet Exception Handler";
        WebException: DotNet WebException;
        WebExceptionStatus: DotNet WebExceptionStatus;
        XmlDoc: DotNet XmlDocument;
        HttpWebResponseError: DotNet HttpWebResponse;
        HttpStatusCode: DotNet HttpStatusCode;
        ResponseInputStream: InStream;
        ErrorText: Text;
        ServiceURL: Text;
    begin
        DotNetExceptionHandler.Collect;

        if not DotNetExceptionHandler.CastToType(WebException, GetDotNetType(WebException)) then
            DotNetExceptionHandler.Rethrow;

        if not IsNull(WebException.Response) then
            if not IsNull(WebException.Response.ResponseUri) then
                ServiceURL := StrSubstNo(ServiceURLTxt, WebException.Response.ResponseUri.AbsoluteUri);

        ErrorText := ConnectionErr + WebException.Message + ServiceURL;
        if not WebException.Status.Equals(WebExceptionStatus.ProtocolError) then
            Error(ErrorText);

        if IsNull(WebException.Response) then
            DotNetExceptionHandler.Rethrow;

        ResponseInputStream := WebException.Response.GetResponseStream;
        TraceLogStreamToTempFile(ResponseInputStream, 'WebExceptionResponse', TempDebugLogTempBlob);

        HttpWebResponseError := WebException.Response;
        if not (HttpWebResponseError.StatusCode.Equals(HttpStatusCode.Found) or
                HttpWebResponseError.StatusCode.Equals(HttpStatusCode.InternalServerError))
        then
            Error(ErrorText);

        XmlDoc := XmlDoc.XmlDocument;
        XmlDoc.Load(ResponseInputStream);

        ErrorText := XMLDOMMgt.FindNodeTextWithNamespace(XmlDoc.DocumentElement, FaultStringXmlPathTxt, 'soap', SoapNamespaceTxt);
        if ErrorText = '' then
            ErrorText := WebException.Message;
        ErrorText := InternalErr + ErrorText + ServiceURL;

        if SupportInfo <> '' then
            ErrorText += '\\' + SupportInfo;
        Error(ErrorText);
    end;

    procedure CheckUrl(Url: Text)
    var
        Uri: DotNet Uri;
        UriKind: DotNet UriKind;
    begin
        if not Uri.TryCreate(Url, UriKind.Absolute, Uri) then
            Error(InvalidUrlErr);

        if not GlobalSkipCheckHttps and not (Uri.Scheme = 'https') then
            Error(NonSecureUrlErr);
    end;

    procedure SetGlobals(RequestBodyInStream: InStream; URL: Text; Username: Text; Password: Text)
    begin
        GlobalRequestBodyInStream := RequestBodyInStream;

        GlobalSkipCheckHttps := false;

        GlobalURL := URL;
        GlobalUsername := Username;
        GlobalPassword := Password;

        GlobalProgressDialogEnabled := true;

        TraceLogEnabled := false;
    end;

    procedure SetTimeout(NewTimeout: Integer)
    begin
        GlobalTimeout := NewTimeout;
    end;

    local procedure CheckGlobals()
    begin
        if GlobalRequestBodyInStream.EOS then
            Error(NoRequestBodyErr);

        if GlobalURL = '' then
            Error(NoServiceAddressErr);

        CheckUrl(GlobalURL);
    end;

    local procedure TraceLogStreamToTempFile(var ToLogInStream: InStream; Name: Text; var TraceLogTempBlob: Codeunit "Temp Blob")
    begin
        if not TraceLogEnabled then
            exit;

        Trace.LogStreamToTempFile(ToLogInStream, Name, TraceLogTempBlob);
    end;

    local procedure TraceLogXmlDocToTempFile(var XmlDoc: DotNet XmlDocument; Name: Text)
    begin
        if not TraceLogEnabled then
            exit;

        Trace.LogXmlDocToTempFile(XmlDoc, Name);
    end;

    procedure SetTraceMode(NewTraceMode: Boolean)
    begin
        TraceLogEnabled := NewTraceMode;
    end;

    procedure DisableHttpsCheck()
    begin
        GlobalSkipCheckHttps := true;
    end;

    procedure DisableProgressDialog()
    begin
        GlobalProgressDialogEnabled := false;
    end;
}

