// THE place where conversion engines are registered. Adding an engine = one line in CreateAll.

using FrameFlow.Core.Conversion;
using FrameFlow.Engines.Archives;
using FrameFlow.Engines.Cad;
using FrameFlow.Engines.Data;
using FrameFlow.Engines.Ebooks;
using FrameFlow.Engines.Email;
using FrameFlow.Engines.Fonts;
using FrameFlow.Engines.Geo;
using FrameFlow.Engines.Hwp;
using FrameFlow.Engines.Hwp.Hwpx;
using FrameFlow.Engines.Icns;
using FrameFlow.Engines.Infrastructure;
using FrameFlow.Engines.Magick;
using FrameFlow.Engines.Media;
using FrameFlow.Engines.Metadata;
using FrameFlow.Engines.Models3D;
using FrameFlow.Engines.Ocr;
using FrameFlow.Engines.Office;
using FrameFlow.Engines.Pdf;
using FrameFlow.Engines.Signed;
using FrameFlow.Engines.Subtitles;
using FrameFlow.Engines.Text;
using FrameFlow.Engines.Vector;
using FrameFlow.Engines.Wic;
using Microsoft.Extensions.Logging;

namespace FrameFlow.Engines;

/// <summary>Creates every built-in converter.</summary>
public static class EngineRegistry
{
    /// <summary>
    /// Instantiates all converters. Order only matters as a tie-breaker when no priority is set, so it mirrors
    /// AppSettings.EnginePriority: built-in engines first, the optional downloads last. Software installed on the
    /// system (Microsoft Office, a system-wide LibreOffice) is never used.
    /// </summary>
    /// <param name="loggers">
    /// The app's log; FFmpeg writes which hardware encoders work and when one failed, LibreOffice when a file needed
    /// its container repacked.
    /// </param>
    public static IReadOnlyList<IConverter> CreateAll(EngineEnvironment env, ILoggerFactory? loggers = null) =>
    [
        new MagickImageConverter(loggers?.CreateLogger<MagickImageConverter>()),
        new FolderIsoConverter(),
        new PdfSharpConverter(),
        new PdfiumConverter(),
        new RhwpConverter(),
        new UnhwpConverter(),
        new MarkdownConverter(),
        new SpreadsheetConverter(),
        new OoxmlConverter(),
        new Office.Slides.SlidesMarkdownConverter(),
        new HwpxConverter(loggers?.CreateLogger<HwpxConverter>()),
        new Translation.TranslatorConverter(loggers?.CreateLogger<Translation.TranslatorConverter>()),
        new ArchiveConverter(loggers?.CreateLogger<ArchiveConverter>()),
        new VectorConverter(),
        new Palettes.PaletteConverter(),
        new IcnsConverter(),
        new FontConverter(),
        new DocxWriterConverter(loggers?.CreateLogger<DocxWriterConverter>()),
        new PdfTextConverter(),
        new PdfSlidesConverter(),
        new PdfTablesConverter(),
        new DocumentTablesConverter(),
        new EmlConverter(),
        new P7mConverter(),
        new WordBackupConverter(),
        new DataConverter(),
        new SubtitleConverter(),
        new WicImageConverter(),
        new WhisperConverter(loggers?.CreateLogger<WhisperConverter>()),
        new ExifToolConverter(),
        new Upscale.UpscalerConverter(loggers?.CreateLogger<Upscale.UpscalerConverter>()),
        new FfmpegConverter(loggers?.CreateLogger<FfmpegConverter>()),
        new CadConverter(),
        new Gcode.GcodeConverter(loggers?.CreateLogger<Gcode.GcodeConverter>()),
        new ModelConverter(),
        new ImageTo3DConverter(),
        new GeoConverter(),
        new EbookConverter(),
        new PandocConverter(),
        new GhostscriptConverter(),
        new VisionConverter(), // before Tesseract: a Mac's OCR step (Tesseract reads the languages Vision doesn't)
        new TesseractConverter(loggers?.CreateLogger<TesseractConverter>()),
        new CalibreConverter(),
        new WeasyPrintConverter(),
        new LibreOfficeConverter(env, loggers?.CreateLogger<LibreOfficeConverter>()),
    ];

    /// <summary>Finds the PDF merger among the converters.</summary>
    public static IPdfMerger? FindPdfMerger(IEnumerable<IConverter> converters) =>
        converters.OfType<IPdfMerger>().FirstOrDefault();

    /// <summary>Finds the engine that writes several pages into one multi-page TIFF.</summary>
    public static ITiffMerger? FindTiffMerger(IEnumerable<IConverter> converters) =>
        converters.OfType<ITiffMerger>().FirstOrDefault();

    /// <summary>Finds the engine that packs several files into one archive ("Compress into one archive").</summary>
    public static IFileCombiner? FindFileCombiner(IEnumerable<IConverter> converters) =>
        converters.OfType<IFileCombiner>().FirstOrDefault();

    /// <summary>The engine that joins videos, audio files and pictures into one (FFmpeg).</summary>
    public static IMediaJoiner? FindMediaJoiner(IEnumerable<IConverter> converters) =>
        converters.OfType<IMediaJoiner>().FirstOrDefault();
}
