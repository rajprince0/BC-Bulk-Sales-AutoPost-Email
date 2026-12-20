codeunit 60509 "BCR Batch Email Counter"
{
    SingleInstance = true;
    var
        SentCount: Integer;
        EmailFailedCount: Integer;
        PostingFailedCount: Integer;
        CounterEnabled: Boolean;
    procedure StartCounting()
    begin
        Clear(SentCount);
        Clear(EmailFailedCount);
        Clear(PostingFailedCount);
        CounterEnabled := true;
    end;
    procedure StopCounting()
    begin
        CounterEnabled := false;
    end;
    procedure IncrementSent()
    begin
        if CounterEnabled then
            SentCount += 1;
    end;
    procedure IncrementEmailFailed()
    begin
        if CounterEnabled then
            EmailFailedCount += 1;
    end;
    procedure IncrementPostingFailed()
    begin
        if CounterEnabled then
            PostingFailedCount += 1;
    end;
    procedure GetResults(var NewSentCount: Integer; var NewEmailFailedCount: Integer)
    begin
        NewSentCount := SentCount;
        NewEmailFailedCount := EmailFailedCount;
    end;
}
