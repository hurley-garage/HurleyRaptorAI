using System.IO;
using System.Text;
using System.Windows.Media.Imaging;

namespace Dashboard.Models;

/// <summary>The file cannot be sent as it is. Raised before any request is made.</summary>
public sealed class AttachmentRejectedException(string name, string reason, Exception? cause = null)
    : InvalidOperationException($"The attachment '{name}' {reason}. Nothing was sent.", cause);

public class AttachmentItem
{
    public string DisplayName { get; set; } = string.Empty;
    public string? FilePath { get; set; }
    public byte[]? RawBytes { get; set; }
    public string MimeType { get; set; } = "application/octet-stream";
    public bool IsImage { get; set; }
    public BitmapSource? PreviewThumbnail { get; set; }

    public static AttachmentItem FromFile(string filePath)
    {
        var ext = Path.GetExtension(filePath).ToLowerInvariant();
        var isImg = ext is ".png" or ".jpg" or ".jpeg" or ".webp" or ".bmp";
        var mime = ext switch
        {
            ".png" => "image/png",
            ".jpg" or ".jpeg" => "image/jpeg",
            ".webp" => "image/webp",
            ".bmp" => "image/bmp",
            ".pdf" => "application/pdf",
            ".json" => "application/json",
            ".txt" => "text/plain",
            ".md" => "text/markdown",
            ".cs" => "text/plain",
            ".csv" => "text/csv",
            ".xaml" or ".xml" or ".csproj" or ".props" or ".targets" or ".config" or ".resx" or ".sln" or ".slnx"
                or ".ps1" or ".psm1" or ".psd1" or ".bat" or ".cmd" or ".sh"
                or ".py" or ".js" or ".ts" or ".html" or ".css" or ".sql"
                or ".yaml" or ".yml" or ".toml" or ".ini" or ".jsonl" or ".tsv" or ".log" or ".diff" or ".patch"
                or ".gitignore" or ".gitattributes" or ".editorconfig" => "text/plain",
            _ => "application/octet-stream"
        };

        BitmapImage? thumb = null;
        if (isImg)
        {
            try
            {
                thumb = new BitmapImage();
                thumb.BeginInit();
                thumb.UriSource = new Uri(filePath, UriKind.Absolute);
                thumb.DecodePixelWidth = 48;
                thumb.CacheOption = BitmapCacheOption.OnLoad;
                thumb.EndInit();
                thumb.Freeze();
            }
            catch (NotSupportedException) when (ext == ".webp" && HasWebpHeader(filePath))
            {
                // Windows previews WebP only if an optional decoder is installed. The file is still valid.
                thumb = null;
            }
        }

        return new AttachmentItem
        {
            DisplayName = Path.GetFileName(filePath),
            FilePath = filePath,
            IsImage = isImg,
            MimeType = mime,
            PreviewThumbnail = thumb
        };
    }

    private static bool HasWebpHeader(string filePath)
    {
        using var file = File.OpenRead(filePath);
        var header = new byte[12];
        return file.ReadAtLeast(header, header.Length, throwOnEndOfStream: false) == header.Length
            && header.AsSpan().StartsWith("RIFF"u8) && header.AsSpan(8).SequenceEqual("WEBP"u8);
    }

    /// <summary>
    /// What every provider sends for this file: its text, or null and the bytes of an image or PDF.
    /// A file that is missing, unsupported or not readable as text is refused, never skipped or altered.
    /// </summary>
    public async Task<(byte[] Bytes, string? Text)> ReadAsync(bool allowBmp, CancellationToken cancellationToken = default)
    {
        var isPdf = MimeType.Equals("application/pdf", StringComparison.OrdinalIgnoreCase);
        var isText = !IsImage && (MimeType.StartsWith("text/", StringComparison.OrdinalIgnoreCase)
            || MimeType.ToLowerInvariant() is "application/json" or "application/xml" or "application/javascript");

        if (IsImage && !(MimeType.ToLowerInvariant() is "image/png" or "image/jpeg" or "image/webp"
            || allowBmp && MimeType.Equals("image/bmp", StringComparison.OrdinalIgnoreCase)))
            throw new AttachmentRejectedException(DisplayName, "is an image type this provider does not accept; save it as PNG or JPEG");
        if (!IsImage && !isPdf && !isText)
            throw new AttachmentRejectedException(DisplayName, "is not a supported image, PDF or text file");

        byte[] bytes;
        try
        {
            bytes = RawBytes ?? await File.ReadAllBytesAsync(FilePath ?? string.Empty, cancellationToken);
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or ArgumentException)
        {
            throw new AttachmentRejectedException(DisplayName, "could not be read", ex);
        }

        if (isText) return (bytes, DecodeText(bytes));
        if (bytes.Length == 0) throw new AttachmentRejectedException(DisplayName, "is empty");
        return (bytes, null);
    }

    // UTF-8, or UTF-16 with its marker (Windows PowerShell writes this). Anything else would reach the
    // model with characters silently replaced, so it is refused.
    private string DecodeText(byte[] bytes)
    {
        Encoding encoding = new UTF8Encoding(true, true);
        foreach (var bigEndian in new[] { false, true })
        {
            var utf16 = new UnicodeEncoding(bigEndian, true, true);
            if (bytes.AsSpan().StartsWith(utf16.Preamble)) encoding = utf16;
        }

        try
        {
            var skip = bytes.AsSpan().StartsWith(encoding.Preamble) ? encoding.Preamble.Length : 0;
            var text = encoding.GetString(bytes, skip, bytes.Length - skip);
            if (!text.Contains('\0')) return text;
        }
        catch (DecoderFallbackException) { }

        throw new AttachmentRejectedException(DisplayName, "is not UTF-8 or UTF-16 text; save it as UTF-8");
    }

    public static AttachmentItem FromClipboardBitmap(BitmapSource bitmap)
    {
        var encoder = new PngBitmapEncoder();
        encoder.Frames.Add(BitmapFrame.Create(bitmap));
        using var ms = new MemoryStream();
        encoder.Save(ms);
        var bytes = ms.ToArray();

        return new AttachmentItem
        {
            DisplayName = $"Screenshot_{DateTime.Now:HHmmss}.png",
            RawBytes = bytes,
            IsImage = true,
            MimeType = "image/png",
            PreviewThumbnail = bitmap
        };
    }
}