-- OLI-it.Web | Schema of the LocalDB null database | 2026-11-28
-- SQL Server Management Objects (SMO), schema only.
-- Source collation: SQL_Latin1_General_CP1_CI_AS. Compatibility level: 100.
-- The built-in dbo schema is supplied by SQL Server.
-- Deployment-specific principals, grants, and credential/key material are excluded.
-- dbo.sp_upgraddiagrams optionally references the legacy dbo.dtproperties table,
-- which is absent in the source database.

CREATE SCHEMA [null]
GO

CREATE SCHEMA [oli]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Knoten](
	[KnotenGuid] [uniqueidentifier] NOT NULL,
	[NetzGuid] [uniqueidentifier] NOT NULL,
	[Knoten] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[weiterBaumGuid] [uniqueidentifier] NULL,
	[weiterNetzGuid] [uniqueidentifier] NULL,
	[VgbOLIs] [int] NOT NULL,
	[VgbGet] [int] NOT NULL,
	[VgbILOs] [int] NOT NULL,
	[VgbFit] [int] NOT NULL,
	[Beschreibung] [nvarchar](3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datum] [datetime] NOT NULL,
	[owner] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[state] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_name] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_description] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_Knoten] PRIMARY KEY CLUSTERED 
(
	[KnotenGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Löcher](
	[LochGuid] [uniqueidentifier] NOT NULL,
	[AnglerGuid] [uniqueidentifier] NULL,
	[NetzGuid] [uniqueidentifier] NOT NULL,
	[KnotenGuid] [uniqueidentifier] NOT NULL,
	[BaumGuid] [uniqueidentifier] NULL,
	[ZweigGuid] [uniqueidentifier] NULL,
	[ILOs] [int] NOT NULL,
	[Fit] [int] NOT NULL,
 CONSTRAINT [PK_Löcher] PRIMARY KEY CLUSTERED 
(
	[LochGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Netz](
	[NetzGuid] [uniqueidentifier] NOT NULL,
	[Netz] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Beschreibung] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datei] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datum] [datetime] NOT NULL,
	[owner] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[state] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_name] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_description] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[RDF] [bit] NULL,
 CONSTRAINT [PK_Netz] PRIMARY KEY CLUSTERED 
(
	[NetzGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Zweig](
	[ZweigGuid] [uniqueidentifier] NOT NULL,
	[BaumGuid] [uniqueidentifier] NOT NULL,
	[Zweig] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[weiterBaumGuid] [uniqueidentifier] NULL,
	[weiterNetzGuid] [uniqueidentifier] NULL,
	[Datum] [datetime] NOT NULL,
	[owner] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[state] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_name] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_Zweig] PRIMARY KEY CLUSTERED 
(
	[ZweigGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Baum](
	[BaumGuid] [uniqueidentifier] NOT NULL,
	[Baum] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Beschreibung] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datei] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datum] [datetime] NOT NULL,
	[owner] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[state] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_name] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[en_description] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_Baum] PRIMARY KEY CLUSTERED 
(
	[BaumGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View dbo.check_Löcher    Script Date: 18.07.2005 17:16:44 ******/
CREATE VIEW [oli].[check_Löcher]
AS
SELECT     oli.Löcher.LochGuid, oli.Netz.Netz, oli.Knoten.Knoten, oli.Baum.Baum, oli.Zweig.Zweig, oli.Löcher.ZweigGuid
FROM         oli.Löcher LEFT OUTER JOIN
                      oli.Zweig ON oli.Löcher.ZweigGuid = oli.Zweig.ZweigGuid LEFT OUTER JOIN
                      oli.Baum ON oli.Löcher.BaumGuid = oli.Baum.BaumGuid LEFT OUTER JOIN
                      oli.Knoten ON oli.Löcher.KnotenGuid = oli.Knoten.KnotenGuid LEFT OUTER JOIN
                      oli.Netz ON oli.Löcher.NetzGuid = oli.Netz.NetzGuid
WHERE     (oli.Löcher.ZweigGuid IS NOT NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Ringe](
	[RingGuid] [uniqueidentifier] NOT NULL,
	[CodeGuid] [uniqueidentifier] NOT NULL,
	[NetzGuid] [uniqueidentifier] NOT NULL,
	[KnotenGuid] [uniqueidentifier] NOT NULL,
	[BaumGuid] [uniqueidentifier] NULL,
	[ZweigGuid] [uniqueidentifier] NULL,
	[OLIs] [int] NOT NULL,
	[Get] [int] NOT NULL,
 CONSTRAINT [PK_Ringe] PRIMARY KEY CLUSTERED 
(
	[RingGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View dbo.check_Ringe    Script Date: 18.07.2005 17:16:51 ******/
CREATE VIEW [oli].[check_Ringe]
AS
SELECT     oli.Ringe.RingGuid, oli.Netz.Netz, oli.Knoten.Knoten, oli.Baum.Baum, oli.Zweig.Zweig, oli.Ringe.BaumGuid, oli.Ringe.ZweigGuid
FROM         oli.Ringe LEFT OUTER JOIN
                      oli.Zweig ON oli.Ringe.ZweigGuid = oli.Zweig.ZweigGuid LEFT OUTER JOIN
                      oli.Baum ON oli.Ringe.BaumGuid = oli.Baum.BaumGuid LEFT OUTER JOIN
                      oli.Knoten ON oli.Ringe.KnotenGuid = oli.Knoten.KnotenGuid LEFT OUTER JOIN
                      oli.Netz ON oli.Ringe.NetzGuid = oli.Netz.NetzGuid
WHERE     (oli.Ringe.ZweigGuid IS NOT NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View dbo.check_Zweig_weiter    Script Date: 18.07.2005 17:17:03 ******/
CREATE VIEW [oli].[check_Zweig_weiter]
AS
SELECT     oli.Zweig.weiterBaumGuid, oli.Baum.Baum, oli.Zweig.weiterNetzGuid, oli.Netz.Netz
FROM         oli.Netz RIGHT OUTER JOIN
                      oli.Zweig ON oli.Netz.NetzGuid = oli.Zweig.weiterNetzGuid LEFT OUTER JOIN
                      oli.Baum ON oli.Zweig.weiterBaumGuid = oli.Baum.BaumGuid
WHERE     (oli.Zweig.weiterBaumGuid IS NOT NULL) AND (oli.Baum.Baum IS NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Angler](
	[AnglerGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[Angler] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Versionsnummer] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[gescannt] [bit] NOT NULL,
	[Datum] [datetime] NOT NULL,
	[Beschreibung] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_AnglerGuid] PRIMARY KEY CLUSTERED 
(
	[AnglerGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.journalAngler    Script Date: 25.05.2005 23:22:44 ******/
/****** Object:  View oli.journalAngler    Script Date: 16.01.2005    ::::   Titel hinzugefügt ******/
CREATE VIEW [oli].[JournalAngler]
AS
SELECT 'A' AS Zeichen, datum AS Datum, AnglerGuid AS Guid, Beschreibung AS Wert, '' AS Datei, Angler AS Titel
FROM  [oli].Angler
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[PostIt](
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[Titel] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[PostIt] [varchar](3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Datum] [datetime] NOT NULL,
	[KooK] [money] NOT NULL,
	[PostItZust] [int] NULL,
	[URL] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datei] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Hits] [int] NOT NULL,
	[Typ] [char](3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_PostItGuid] PRIMARY KEY CLUSTERED 
(
	[PostItGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.journalPostIt    Script Date: 25.05.2005 23:22:26 ******/
/****** Object:  View oli.journalPostIt    Script Date: 15.06.2004 00:34:39 *****
***** Objekt:  Sicht [oli].journalPostIt    Skriptdatum: 02.09.2003 01:01:11 *****
***** Object:  View [oli].journalPostIt    Script Date: 28.05.2002 16:34:49 ******/
CREATE VIEW [oli].[JournalPostIt]
AS
SELECT 'P' AS Zeichen, Datum, PostItGuid AS Guid, PostIt AS Wert, Datei, Titel
FROM  [oli].PostIt
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Stamm](
	[StammGuid] [uniqueidentifier] NOT NULL,
	[Stamm] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[gebDate] [datetime] NULL,
	[Tel] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[eMail] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[KooK] [money] NULL,
	[Datum] [datetime] NOT NULL,
	[Unterschrift] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Versionsnummer] [nvarchar](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Bank] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[BLZ] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Kto] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Datei] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Beschreibung] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Link] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[zuQID] [int] NOT NULL,
 CONSTRAINT [PK_StammGuid] PRIMARY KEY CLUSTERED 
(
	[StammGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [IX_Stamm] UNIQUE NONCLUSTERED 
(
	[Stamm] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.journalStamm    Script Date: 25.05.2005 23:21:57 ******/
/****** Object:  View oli.journalStamm    Script Date: 15.06.2004 00:34:19 *****
***** Objekt:  Sicht [oli].journalStamm    Skriptdatum: 02.09.2003 01:01:11 *****
***** Object:  View [oli].journalStamm    Script Date: 28.05.2002 16:34:49 ******/
CREATE VIEW [oli].[JournalStamm]
AS
SELECT 'S' AS Zeichen, Datum, StammGuid AS Guid, Beschreibung AS Wert, Datei, Stamm AS Titel
FROM  [oli].Stamm
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Tollis](
	[StammGuid] [uniqueidentifier] NOT NULL,
	[TopLabGuid] [uniqueidentifier] NOT NULL,
	[Toll] [smallint] NULL,
	[TollText] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[datum] [datetime] NULL,
 CONSTRAINT [PK_Tollis] PRIMARY KEY CLUSTERED 
(
	[StammGuid] ASC,
	[TopLabGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.JournalToll    Script Date: 13.06.2005 14:52:42 ******/
CREATE VIEW [oli].[JournalToll]
AS
SELECT     'X' AS Zeichen, datum, TopLabGuid AS Guid, TollText AS Wert, '' AS Datei, CONVERT(nvarchar, Toll) + N'%' AS Titel
FROM         [oli].Tollis
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[TopLab](
	[TopLabGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[Titel] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TopLab] [nvarchar](3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[URL] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Lohn] [money] NOT NULL,
	[Datum] [datetime] NOT NULL,
	[Datei] [nvarchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[TopTopLabGuid] [uniqueidentifier] NULL,
	[Typ] [char](3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_TopLabGuid] PRIMARY KEY CLUSTERED 
(
	[TopLabGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.journalTopLab    Script Date: 25.05.2005 23:23:00 ******/
/****** Object:  View oli.journalTopLab    Script Date: 16.01.2005    ::::   Titel hinzugefügt  ******/
CREATE VIEW [oli].[JournalTopLab]
AS
SELECT 'T' AS Zeichen, datum AS Datum, TopLabGuid AS Guid, TopLab AS Wert, datei AS Datei, Titel
FROM  [oli].TopLab
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Spiegel](
	[CodeGuid] [uniqueidentifier] NOT NULL,
	[AnglerGuid] [uniqueidentifier] NOT NULL,
	[status] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[zeit] [datetime] NULL,
	[gelesen] [datetime] NULL,
 CONSTRAINT [PK_CodeGuid_AnglerGuid] PRIMARY KEY CLUSTERED 
(
	[CodeGuid] ASC,
	[AnglerGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[Code](
	[CodeGuid] [uniqueidentifier] NOT NULL,
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[CodeZust] [int] NULL,
	[Kommentar] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[gescannt] [bit] NOT NULL,
	[Versionsnummer] [char](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_CodeGuid] PRIMARY KEY CLUSTERED 
(
	[CodeGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht [oli].PostItAngler    Skriptdatum: 12.06.2004 01:51:11 ******/
CREATE VIEW [oli].[PostItAngler]
AS
SELECT oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Angler.AnglerGuid, oli.Angler.Angler, oli.Stamm.Datei AS Sdatei, oli.PostIt.PostIt, 
               oli.PostIt.Datei AS PDatei, oli.PostIt.PostItGuid, oli.PostIt.Titel, oli.Angler.Beschreibung
FROM  oli.Stamm INNER JOIN
               oli.Angler ON oli.Stamm.StammGuid = oli.Angler.StammGuid INNER JOIN
               oli.Spiegel ON oli.Angler.AnglerGuid = oli.Spiegel.AnglerGuid INNER JOIN
               oli.Code ON oli.Spiegel.CodeGuid = oli.Code.CodeGuid INNER JOIN
               oli.PostIt ON oli.Code.PostItGuid = oli.PostIt.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht [oli].PostItCode    Skriptdatum: 02.09.2003 01:01:11 ******/
CREATE VIEW [oli].[PostItCode]
AS
SELECT oli.Code.CodeGuid, oli.Code.StammGuid, oli.Code.PostItGuid, oli.Code.CodeZust, oli.Code.Kommentar, oli.Code.gescannt, oli.Code.Versionsnummer, 
               COUNT(*) AS AnzA
FROM  oli.Code LEFT OUTER JOIN
               oli.Spiegel ON oli.Code.CodeGuid = oli.Spiegel.CodeGuid
GROUP BY oli.Code.CodeGuid, oli.Code.PostItGuid, oli.Code.CodeZust, oli.Code.Kommentar, oli.Code.Versionsnummer, oli.Code.gescannt, oli.Code.StammGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Wurzeln](
	[StammGuid] [uniqueidentifier] NOT NULL,
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[StammZust] [int] NOT NULL,
	[bezahlt] [money] NOT NULL,
	[Frist] [datetime] NULL,
	[gemailt] [bit] NOT NULL,
	[closed] [bit] NOT NULL,
 CONSTRAINT [PK_StammGuid_PostItGuid] PRIMARY KEY CLUSTERED 
(
	[StammGuid] ASC,
	[PostItGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht oli.PostItStamm    Skriptdatum: 18.01.2004 00:28:49 ******/
/****** Objekt:  Sicht [oli].PostItStamm    Skriptdatum: 02.09.2003 01:01:11 ******/
CREATE VIEW [oli].[PostItStamm]
AS
SELECT oli.Wurzeln.PostItGuid, oli.Wurzeln.bezahlt, oli.Wurzeln.Frist, oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Stamm.KooK, oli.Stamm.Datum, 
               oli.Stamm.Datei, oli.Wurzeln.StammZust, oli.Wurzeln.closed
FROM  oli.Stamm INNER JOIN
               oli.Wurzeln ON oli.Stamm.StammGuid = oli.Wurzeln.StammGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht oli.StammPostItTopLabTollis    Skriptdatum: 16.12.2003 00:50:50 ******/
/****** Objekt:  Sicht [oli].StammPostItTopLabTollis    Skriptdatum: 02.09.2003 01:01:11 *****
*/
CREATE VIEW [oli].[StammPostItTopLabTollis]
AS
SELECT oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Tollis.Toll, oli.TopLab.TopLabGuid, oli.TopLab.TopLab, oli.TopLab.StammGuid AS TStammGuid, 
               oli.PostIt.PostItGuid, oli.PostIt.PostIt, Stamm_1.Stamm AS TStamm
FROM  oli.Stamm INNER JOIN
               oli.Tollis ON oli.Stamm.StammGuid = oli.Tollis.StammGuid RIGHT OUTER JOIN
               oli.TopLab LEFT OUTER JOIN
               oli.Stamm Stamm_1 ON oli.TopLab.StammGuid = Stamm_1.StammGuid ON oli.Tollis.TopLabGuid = oli.TopLab.TopLabGuid RIGHT OUTER JOIN
               oli.PostIt ON oli.TopLab.PostItGuid = oli.PostIt.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[tblTuerLog](
	[TuerLogID] [int] IDENTITY(1,1) NOT NULL,
	[datum] [datetime] NULL,
	[ip] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[host] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[eglsguid] [uniqueidentifier] NULL,
	[sguid] [uniqueidentifier] NULL,
	[aguid] [uniqueidentifier] NULL,
	[pguid] [uniqueidentifier] NULL,
	[cguid] [uniqueidentifier] NULL,
	[tguid] [uniqueidentifier] NULL,
	[kommentar] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_tblTuerLog] PRIMARY KEY CLUSTERED 
(
	[TuerLogID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht dbo.TuerLog    Skriptdatum: 01.10.2003 16:57:12 *****
*/
CREATE VIEW [oli].[TuerLog]
AS
SELECT oli.tblTuerLog.datum, oli.tblTuerLog.ip, oli.tblTuerLog.host, Stamm_1.Stamm AS eglStamm, oli.Stamm.Stamm, oli.PostIt.PostIt, oli.tblTuerLog.kommentar, oli.Angler.Angler, 
               oli.TopLab.TopLab
FROM  oli.tblTuerLog LEFT OUTER JOIN
               oli.TopLab ON oli.tblTuerLog.tguid = oli.TopLab.TopLabGuid LEFT OUTER JOIN
               oli.Angler ON oli.tblTuerLog.aguid = oli.Angler.AnglerGuid LEFT OUTER JOIN
               oli.Stamm ON oli.tblTuerLog.sguid = oli.Stamm.StammGuid LEFT OUTER JOIN
               oli.Stamm Stamm_1 ON oli.tblTuerLog.eglsguid = Stamm_1.StammGuid LEFT OUTER JOIN
               oli.PostIt ON oli.tblTuerLog.pguid = oli.PostIt.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.UnionJournale    Script Date: 13.06.2005 14:54:38 ******/
CREATE VIEW [oli].[UnionJournale]
AS
SELECT     *
FROM         [oli].JournalStamm
UNION
SELECT     *
FROM         [oli].JournalPostIt
UNION
SELECT     *
FROM         [oli].JournalAngler
UNION
SELECT     *
FROM         [oli].JournalTopLab
UNION
SELECT     *
FROM         [oli].JournalToll
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Anzahl_Angler_PostIt    Skriptdatum: 02.09.2003 00:52:19 ******/
CREATE FUNCTION [oli].[Anzahl_Angler_PostIt]()
RETURNS TABLE
AS
RETURN ( SELECT [oli].Code.PostItGuid, COUNT(*) AS AnzA
FROM  [oli].Spiegel INNER JOIN
               [oli].Code ON [oli].Spiegel.CodeGuid = [oli].Code.CodeGuid
GROUP BY [oli].Code.PostItGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Anzahl_PostIt_Stamm    Skriptdatum: 07.09.2003 18:31:44 ******/
CREATE FUNCTION [oli].[Anzahl_PostIt_Stamm]()
RETURNS TABLE
AS
RETURN ( SELECT StammGuid, COUNT(*) AS AnzP
FROM  [oli].Wurzeln
GROUP BY StammGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Anzahl_Stamm_PostIt    Skriptdatum: 02.09.2003 00:52:19 ******/
CREATE FUNCTION [oli].[Anzahl_Stamm_PostIt]()
RETURNS TABLE
AS
RETURN ( SELECT PostItGuid, COUNT(*) AS AnzS
FROM  [oli].Wurzeln
GROUP BY PostItGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Anzahl_TopLab_PostIt    Skriptdatum: 02.09.2003 00:52:19 ******/
CREATE FUNCTION [oli].[Anzahl_TopLab_PostIt]()
RETURNS TABLE
AS
RETURN ( SELECT PostItGuid, COUNT(*) AS AnzT
FROM  [oli].TopLab
GROUP BY PostItGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Anzahl_TopLab_Stamm    Skriptdatum: 08.09.2003 23:08:05 ******/
CREATE FUNCTION [oli].[Anzahl_TopLab_Stamm]()
RETURNS TABLE
AS
RETURN ( SELECT [oli].Stamm.StammGuid, [oli].Stamm.Stamm, COUNT(*) AS AnzT
FROM  [oli].TopLab INNER JOIN
               [oli].Stamm ON [oli].TopLab.StammGuid = [oli].Stamm.StammGuid
GROUP BY [oli].Stamm.StammGuid, [oli].Stamm.Stamm )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].AnzSum_PostIt_Angler    Skriptdatum: 02.09.2003 00:52:19 ******/
CREATE FUNCTION [oli].[AnzSum_PostIt_Angler]()
RETURNS TABLE
AS
RETURN ( SELECT [oli].Angler.AnglerGuid, COUNT(*) AS AnzP, SUM([oli].PostIt.KooK) AS SumT
FROM  [oli].Spiegel INNER JOIN
               [oli].Code ON [oli].Spiegel.CodeGuid = [oli].Code.CodeGuid INNER JOIN
               [oli].PostIt ON [oli].Code.PostItGuid = [oli].PostIt.PostItGuid INNER JOIN
               [oli].Angler ON [oli].Spiegel.AnglerGuid = [oli].Angler.AnglerGuid
GROUP BY [oli].Angler.AnglerGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion [oli].Durchschnitt_Tollis_TopLab    Skriptdatum: 02.09.2003 00:52:19 ******/
CREATE FUNCTION [oli].[Durchschnitt_Tollis_TopLab]()
RETURNS TABLE
AS
RETURN ( SELECT [oli].TopLab.TopLabGuid, AVG([oli].Tollis.Toll) AS DurchToll
FROM  [oli].TopLab LEFT OUTER JOIN
               [oli].Tollis ON [oli].TopLab.TopLabGuid = [oli].Tollis.TopLabGuid
GROUP BY [oli].TopLab.TopLabGuid )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Benutzerdefinierte Funktion oli.Unclosed_Stamm_PostIt    Skriptdatum: 19.01.2004 00:49:52 ******/
CREATE FUNCTION [oli].[Unclosed_Stamm_PostIt]()
RETURNS TABLE
AS
RETURN ( SELECT PostItGuid, closed
FROM  oli.Wurzeln
GROUP BY PostItGuid, closed
HAVING (closed = 0) )
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.FristAbgelaufen    Script Date: 20.05.2005 00:16:03 ******/
/****** die Spalte fuer den Titel ist aufgenommen worden ***************************/
CREATE VIEW [oli].[FristAbgelaufen]
AS
SELECT oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Stamm.eMail, oli.PostIt.PostItGuid, oli.PostIt.Titel, oli.PostIt.PostIt, oli.Wurzeln.bezahlt, oli.Wurzeln.Frist, 
               oli.Wurzeln.gemailt, oli.Wurzeln.closed, Anzahl_TopLab_PostIt.AnzT
FROM  oli.Stamm INNER JOIN
               oli.Wurzeln ON oli.Stamm.StammGuid = oli.Wurzeln.StammGuid INNER JOIN
               oli.PostIt ON oli.Wurzeln.PostItGuid = oli.PostIt.PostItGuid LEFT OUTER JOIN
               oli.Anzahl_TopLab_PostIt() Anzahl_TopLab_PostIt ON oli.Wurzeln.PostItGuid = Anzahl_TopLab_PostIt.PostItGuid
WHERE (oli.Wurzeln.Frist < GETDATE()) AND (oli.Wurzeln.closed = 0)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.PostIt_Anzahlen    Script Date: 02.07.2005 00:49:34 ******/
CREATE VIEW [oli].[PostIt_Anzahlen]
AS
SELECT     Anzahl_Stamm_PostIt.AnzS, Anzahl_Angler_PostIt.AnzA, Anzahl_TopLab_PostIt.AnzT, oli.PostIt.PostItGuid, oli.PostIt.PostIt, oli.PostIt.Datum, 
                      oli.PostIt.KooK, oli.PostIt.PostItZust, oli.PostIt.Datei, Unclosed_Stamm_PostIt.closed, oli.PostIt.Titel, oli.PostIt.URL, oli.PostIt.Typ
FROM         oli.PostIt LEFT OUTER JOIN
                      oli.Unclosed_Stamm_PostIt() Unclosed_Stamm_PostIt ON oli.PostIt.PostItGuid = Unclosed_Stamm_PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Anzahl_TopLab_PostIt() Anzahl_TopLab_PostIt ON oli.PostIt.PostItGuid = Anzahl_TopLab_PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Anzahl_Stamm_PostIt() Anzahl_Stamm_PostIt ON oli.PostIt.PostItGuid = Anzahl_Stamm_PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Anzahl_Angler_PostIt() Anzahl_Angler_PostIt ON oli.PostIt.PostItGuid = Anzahl_Angler_PostIt.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [oli].[PostItTopLab]
AS
SELECT     oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Stamm.Datei AS sdatei, oli.PostIt.PostItGuid, oli.PostIt.PostIt, oli.PostIt.Datei AS pdatei, AVG(oli.Tollis.Toll) 
                      AS MittelToll, Durchschnitt_Tollis_TopLab.DurchToll, oli.TopLab.TopLabGuid, oli.TopLab.datei AS tdatei, oli.TopLab.Lohn, oli.TopLab.datum, 
                      oli.TopLab.TopLab, oli.TopLab.URL AS TURL, oli.PostIt.URL AS PURL, oli.TopLab.TopTopLabGuid, oli.TopLab.Titel
FROM         oli.TopLab LEFT OUTER JOIN
                      oli.Durchschnitt_Tollis_TopLab() Durchschnitt_Tollis_TopLab ON oli.TopLab.TopLabGuid = Durchschnitt_Tollis_TopLab.TopLabGuid LEFT OUTER JOIN
                      oli.PostIt ON oli.TopLab.PostItGuid = oli.PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Tollis ON oli.TopLab.TopLabGuid = oli.Tollis.TopLabGuid LEFT OUTER JOIN
                      oli.Stamm ON oli.TopLab.StammGuid = oli.Stamm.StammGuid
GROUP BY oli.Stamm.Stamm, oli.PostIt.PostIt, oli.TopLab.datei, oli.TopLab.Lohn, oli.TopLab.datum, oli.TopLab.TopLab, oli.PostIt.Datei, oli.Stamm.Datei, 
                      oli.TopLab.URL, Durchschnitt_Tollis_TopLab.DurchToll, oli.PostIt.PostItGuid, oli.Stamm.StammGuid, oli.TopLab.TopLabGuid, oli.PostIt.URL, 
                      oli.TopLab.TopTopLabGuid, oli.TopLab.Titel
HAVING      (oli.TopLab.TopTopLabGuid IS NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [oli].[StammAngler]
AS
SELECT     oli.Angler.StammGuid, oli.Angler.AnglerGuid, oli.Angler.Angler, AnzSum_PostIt_Angler.AnzP, AnzSum_PostIt_Angler.SumT, oli.Angler.Beschreibung, 
                      oli.Angler.Datum
FROM         oli.Angler LEFT OUTER JOIN
                      oli.AnzSum_PostIt_Angler() AnzSum_PostIt_Angler ON oli.Angler.AnglerGuid = AnzSum_PostIt_Angler.AnglerGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Inbox](
	[InboxGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NULL,
	[TopLabGuid] [uniqueidentifier] NULL,
	[gelesen] [datetime] NULL,
	[Datum] [datetime] NULL,
	[gesehen] [datetime] NULL,
	[gemailt] [datetime] NULL,
 CONSTRAINT [PK_Inbox] PRIMARY KEY CLUSTERED 
(
	[InboxGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.StammInbox    Script Date: 28.11.2004 02:34:07 ******/
CREATE VIEW [oli].[StammInbox]
AS
SELECT TOP 100 PERCENT oli.Inbox.InboxGuid, oli.Inbox.StammGuid, oli.Inbox.gelesen, oli.Inbox.Datum, oli.PostIt.PostItGuid, oli.PostIt.PostIt, 
               oli.TopLab.TopLabGuid, oli.TopLab.TopLab, Durchschnitt_Tollis_TopLab.DurchToll, oli.TopLab.datei AS TDatei, oli.TopLab.datum AS TDatum, 
               oli.Inbox.gesehen, Unclosed_Stamm_PostIt.closed, oli.TopLab.Titel AS TTitel, oli.PostIt.Titel AS PTitel, oli.PostIt.Datei AS PDatei
FROM  oli.TopLab INNER JOIN
               oli.PostIt ON oli.TopLab.PostItGuid = oli.PostIt.PostItGuid INNER JOIN
               oli.Durchschnitt_Tollis_TopLab() Durchschnitt_Tollis_TopLab ON oli.TopLab.TopLabGuid = Durchschnitt_Tollis_TopLab.TopLabGuid INNER JOIN
               oli.Inbox ON oli.TopLab.TopLabGuid = oli.Inbox.TopLabGuid LEFT OUTER JOIN
               oli.Unclosed_Stamm_PostIt() Unclosed_Stamm_PostIt ON oli.PostIt.PostItGuid = Unclosed_Stamm_PostIt.PostItGuid
WHERE (oli.Inbox.gelesen IS NULL)
ORDER BY oli.Inbox.Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[News](
	[NewsGuid] [uniqueidentifier] NOT NULL,
	[AnglerGuid] [uniqueidentifier] NULL,
	[CodeGuid] [uniqueidentifier] NULL,
	[Datum] [datetime] NULL,
	[gelesen] [datetime] NULL,
	[gesehen] [datetime] NULL,
	[gemailt] [datetime] NULL,
 CONSTRAINT [PK_News] PRIMARY KEY CLUSTERED 
(
	[NewsGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [oli].[StammNews]
AS
SELECT     TOP 100 PERCENT oli.Angler.AnglerGuid, oli.Angler.Angler, oli.Angler.StammGuid, oli.News.NewsGuid, oli.News.CodeGuid, oli.News.Datum, oli.News.gelesen, 
                      oli.PostIt.PostItGuid, oli.PostIt.PostIt, oli.PostIt.Datum AS PDatum, oli.PostIt.Datei, Anzahl_TopLab_PostIt.AnzT, oli.News.gesehen, Unclosed_Stamm_PostIt.closed, 
                      oli.PostIt.Titel, oli.PostIt.KooK
FROM         oli.Angler INNER JOIN
                      oli.News ON oli.Angler.AnglerGuid = oli.News.AnglerGuid INNER JOIN
                      oli.Code ON oli.News.CodeGuid = oli.Code.CodeGuid INNER JOIN
                      oli.PostIt ON oli.Code.PostItGuid = oli.PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Unclosed_Stamm_PostIt() AS Unclosed_Stamm_PostIt ON oli.PostIt.PostItGuid = Unclosed_Stamm_PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Anzahl_TopLab_PostIt() AS Anzahl_TopLab_PostIt ON oli.PostIt.PostItGuid = Anzahl_TopLab_PostIt.PostItGuid
WHERE     (oli.News.gelesen IS NULL)
ORDER BY oli.Angler.Angler, oli.PostIt.Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View oli.StammPostIt    Script Date: 02.07.2005 00:48:41 ******/
/****** Objekt:  Sicht oli.StammPostIt    Skriptdatum: 18.01.2004 02:32:06 *****
***** Objekt:  Sicht [oli].StammPostIt    Skriptdatum: 15.09.2003 23:40:39 *****

*/
CREATE VIEW [oli].[StammPostIt]
AS
SELECT DISTINCT 
                      oli.Wurzeln.StammGuid, oli.Wurzeln.StammZust, oli.Wurzeln.bezahlt, oli.Wurzeln.Frist, oli.Wurzeln.closed AS wclosed, oli.Wurzeln.gemailt, 
                      oli.PostIt_Anzahlen.*
FROM         oli.Wurzeln LEFT OUTER JOIN
                      oli.PostIt_Anzahlen ON oli.Wurzeln.PostItGuid = oli.PostIt_Anzahlen.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [oli].[StammTopLab]
AS
SELECT     oli.PostIt.PostItGuid, oli.PostIt.PostIt, oli.PostIt.Datum AS Pdatum, oli.PostIt.KooK, oli.PostIt.Datei AS Pdatei, oli.TopLab.TopLabGuid, 
                      oli.TopLab.TopLab, oli.TopLab.StammGuid, oli.TopLab.Lohn, oli.TopLab.datum AS Tdatum, oli.TopLab.datei AS Tdatei, 
                      Durchschnitt_Tollis_TopLab.DurchToll, oli.PostIt.URL AS PURL, oli.TopLab.URL AS TURL, oli.PostIt.Titel AS PTitel, oli.TopLab.Titel AS TTitel
FROM         oli.PostIt LEFT OUTER JOIN
                      oli.TopLab ON oli.PostIt.PostItGuid = oli.TopLab.PostItGuid LEFT OUTER JOIN
                      oli.Durchschnitt_Tollis_TopLab() Durchschnitt_Tollis_TopLab ON oli.TopLab.TopLabGuid = Durchschnitt_Tollis_TopLab.TopLabGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [oli].[TopLabTopLab]
AS
SELECT     oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Stamm.Datei AS sdatei, oli.PostIt.PostItGuid, oli.PostIt.PostIt, oli.PostIt.Datei AS pdatei, AVG(oli.Tollis.Toll) 
                      AS MittelToll, Durchschnitt_Tollis_TopLab.DurchToll, oli.TopLab.TopLabGuid, oli.TopLab.Datei AS tdatei, oli.TopLab.Lohn, oli.TopLab.Datum, 
                      oli.TopLab.TopLab, oli.TopLab.URL AS TURL, oli.PostIt.URL AS PURL, oli.TopLab.TopTopLabGuid, oli.TopLab.Titel
FROM         oli.TopLab LEFT OUTER JOIN
                      oli.Durchschnitt_Tollis_TopLab() Durchschnitt_Tollis_TopLab ON oli.TopLab.TopLabGuid = Durchschnitt_Tollis_TopLab.TopLabGuid LEFT OUTER JOIN
                      oli.PostIt ON oli.TopLab.PostItGuid = oli.PostIt.PostItGuid LEFT OUTER JOIN
                      oli.Tollis ON oli.TopLab.TopLabGuid = oli.Tollis.TopLabGuid LEFT OUTER JOIN
                      oli.Stamm ON oli.TopLab.StammGuid = oli.Stamm.StammGuid
GROUP BY oli.Stamm.Stamm, oli.PostIt.PostIt, oli.TopLab.Datei, oli.TopLab.Lohn, oli.TopLab.Datum, oli.TopLab.TopLab, oli.PostIt.Datei, oli.Stamm.Datei, 
                      oli.TopLab.URL, Durchschnitt_Tollis_TopLab.DurchToll, oli.PostIt.PostItGuid, oli.Stamm.StammGuid, oli.TopLab.TopLabGuid, oli.PostIt.URL, 
                      oli.TopLab.TopTopLabGuid, oli.TopLab.Titel
HAVING      (oli.TopLab.TopTopLabGuid IS NOT NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Sicht oli.AnglerPostIt    Skriptdatum: 28.12.2003 02:17:52 *****
***** Objekt:  Sicht [oli].AnglerPostIt    Skriptdatum: 02.09.2003 01:01:11 ******/
CREATE VIEW [oli].[AnglerPostIt]
AS
SELECT     oli.Spiegel.AnglerGuid, oli.Spiegel.CodeGuid, oli.Spiegel.gelesen, oli.PostIt_Anzahlen.*
FROM         oli.Spiegel INNER JOIN
                      oli.Code ON oli.Spiegel.CodeGuid = oli.Code.CodeGuid INNER JOIN
                      oli.PostIt_Anzahlen ON oli.Code.PostItGuid = oli.PostIt_Anzahlen.PostItGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  View dbo.StammDurchToll    Script Date: 16.06.2006 13:51:32 ******/
CREATE VIEW [oli].[StammDurchToll]
AS
SELECT     oli.Stamm.Stamm, oli.Stamm.StammGuid, AVG(oli.StammTopLab.DurchToll) AS DurchToll
FROM         oli.Stamm LEFT OUTER JOIN
                      oli.StammTopLab ON oli.Stamm.StammGuid = oli.StammTopLab.StammGuid
GROUP BY oli.Stamm.Stamm, oli.Stamm.StammGuid
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[counter](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[zeit] [datetime] NOT NULL,
	[ip] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[host] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[site] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ref] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[url] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[OliUser] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_counter] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[Extras](
	[ExtrasGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[hilfe] [bit] NOT NULL,
	[werbefrei] [bit] NOT NULL,
	[freakmode] [bit] NOT NULL,
	[newsletter] [bit] NOT NULL,
	[newT] [bit] NOT NULL,
	[newP] [bit] NOT NULL,
	[fristablauf] [bit] NOT NULL,
	[gutschrift] [bit] NOT NULL,
	[tipps] [bit] NOT NULL,
	[HtmlMail] [bit] NOT NULL,
	[showclosed] [bit] NOT NULL,
	[sort] [char](5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[descend] [bit] NOT NULL,
	[ZeilenZahl] [int] NOT NULL,
	[TxtOnly] [bit] NOT NULL,
 CONSTRAINT [PK_Extras] PRIMARY KEY CLUSTERED 
(
	[ExtrasGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[History](
	[HistoryGuid] [uniqueidentifier] NOT NULL,
	[Datum] [datetime] NULL,
	[BoundKooK] [money] NULL,
	[FlowKooK] [money] NULL,
	[AnzStämme] [int] NULL,
	[AnzPostIt] [int] NULL,
	[AnzTopLab] [int] NULL,
	[AnzAngler] [int] NULL,
	[AnzX] [int] NULL,
	[Provision] [money] NULL,
	[SummeStammKonto] [money] NULL,
	[SummePostItKonto] [money] NULL,
 CONSTRAINT [PK_History] PRIMARY KEY CLUSTERED 
(
	[HistoryGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[metalog](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[zeit] [datetime] NOT NULL,
	[ip] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[host] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[site] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ref] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[url] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[OliUser] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_metalog] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[PostItKonto](
	[PostItKontoID] [int] IDENTITY(1,1) NOT NULL,
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[Datum] [datetime] NOT NULL,
	[Kommentar] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Betrag] [money] NOT NULL,
	[StammGuid] [uniqueidentifier] NULL,
	[TopLabGuid] [uniqueidentifier] NULL,
 CONSTRAINT [PK_PostItKonto] PRIMARY KEY CLUSTERED 
(
	[PostItKontoID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Provision](
	[ProvisionGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[PostItGuid] [uniqueidentifier] NOT NULL,
	[Datum] [datetime] NOT NULL,
	[Betrag] [decimal](18, 4) NOT NULL,
 CONSTRAINT [PK_Provision] PRIMARY KEY CLUSTERED 
(
	[ProvisionGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Q](
	[QID] [int] IDENTITY(1,1) NOT NULL,
	[Q] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[S] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[w] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[P] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[A] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[x] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[C] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[R] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[L] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[T] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[N] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[K] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[B] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Z] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[O] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[g] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[I] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[f] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[S_P] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[S_A] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[A_L] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[A_X] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[X_T] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[S_T] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[P_S] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[P_C] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[P_X] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[C_R] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[C_X] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[P_T] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_Q] PRIMARY KEY CLUSTERED 
(
	[QID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[ServiceLog](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[datum] [datetime] NOT NULL,
	[ip] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[target] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[service] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[stamm] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[emailid] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[kommentar] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_ServiceLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[ShortCuts](
	[ShortCutsGuid] [uniqueidentifier] NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[ShortCut] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[auto] [bit] NOT NULL,
 CONSTRAINT [PK_ShortCuts] PRIMARY KEY CLUSTERED 
(
	[ShortCutsGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [oli].[StammKonto](
	[StammKontoID] [int] IDENTITY(1,1) NOT NULL,
	[StammGuid] [uniqueidentifier] NOT NULL,
	[Datum] [datetime] NOT NULL,
	[Kommentar] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Betrag] [money] NOT NULL,
	[PostItGuid] [uniqueidentifier] NULL,
	[TopLabGuid] [uniqueidentifier] NULL,
 CONSTRAINT [PK_StammKonto] PRIMARY KEY CLUSTERED 
(
	[StammKontoID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [oli].[Strings](
	[StringsGuid] [uniqueidentifier] NOT NULL,
	[ShortCutsGuid] [uniqueidentifier] NULL,
	[NetzGuid] [uniqueidentifier] NOT NULL,
	[KnotenGuid] [uniqueidentifier] NOT NULL,
	[BaumGuid] [uniqueidentifier] NULL,
	[ZweigGuid] [uniqueidentifier] NULL,
	[Verb] [int] NOT NULL,
	[Attrib] [int] NOT NULL,
 CONSTRAINT [PK_Strings] PRIMARY KEY CLUSTERED 
(
	[StringsGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO

CREATE NONCLUSTERED INDEX [Idx_PostItGuid] ON [oli].[Code]
(
	[PostItGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_Löcher_AnglerGuid] ON [oli].[Löcher]
(
	[AnglerGuid] ASC,
	[NetzGuid] ASC,
	[KnotenGuid] ASC,
	[BaumGuid] ASC,
	[ZweigGuid] ASC,
	[ILOs] ASC,
	[Fit] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_Ringe_CodeGuid] ON [oli].[Ringe]
(
	[CodeGuid] ASC,
	[NetzGuid] ASC,
	[KnotenGuid] ASC,
	[BaumGuid] ASC,
	[ZweigGuid] ASC,
	[OLIs] ASC,
	[Get] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_Spiegel_Angler] ON [oli].[Spiegel]
(
	[AnglerGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_TopLab_PostItGuid] ON [oli].[TopLab]
(
	[PostItGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_TopLab_StammGuid] ON [oli].[TopLab]
(
	[StammGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_TopTopLabGuid] ON [oli].[TopLab]
(
	[TopTopLabGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_Wurzeln_PostItGuid] ON [oli].[Wurzeln]
(
	[PostItGuid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [Idx_Wurzeln_PostItGuid_closed] ON [oli].[Wurzeln]
(
	[PostItGuid] ASC,
	[closed] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

ALTER TABLE [oli].[Angler] ADD  CONSTRAINT [DF_Angler_AnglerGuid]  DEFAULT (newid()) FOR [AnglerGuid]
GO

ALTER TABLE [oli].[Baum] ADD  CONSTRAINT [DF_Baum_BaumGuid]  DEFAULT (newid()) FOR [BaumGuid]
GO

ALTER TABLE [oli].[Code] ADD  CONSTRAINT [DF__Code__rowguid]  DEFAULT (newid()) FOR [CodeGuid]
GO

ALTER TABLE [oli].[Code] ADD  CONSTRAINT [DF_Code_gescannt]  DEFAULT ((0)) FOR [gescannt]
GO

ALTER TABLE [oli].[counter] ADD  CONSTRAINT [DF_counter_zeit]  DEFAULT (getdate()) FOR [zeit]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF__Extras__rowguid]  DEFAULT (newid()) FOR [ExtrasGuid]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_hilfe]  DEFAULT ((1)) FOR [hilfe]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_werbefrei]  DEFAULT ((0)) FOR [werbefrei]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_freakmode]  DEFAULT ((0)) FOR [freakmode]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_newsletter]  DEFAULT ((1)) FOR [newsletter]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_newT]  DEFAULT ((1)) FOR [newT]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_newP]  DEFAULT ((0)) FOR [newP]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_fristablauf]  DEFAULT ((1)) FOR [fristablauf]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_gutschrift]  DEFAULT ((1)) FOR [gutschrift]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_tipps]  DEFAULT ((1)) FOR [tipps]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_HtmlMail]  DEFAULT ((1)) FOR [HtmlMail]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_showclosed]  DEFAULT ((0)) FOR [showclosed]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_sort]  DEFAULT ('datum') FOR [sort]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_descend]  DEFAULT ((1)) FOR [descend]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_ZeilenZahl]  DEFAULT ((5)) FOR [ZeilenZahl]
GO

ALTER TABLE [oli].[Extras] ADD  CONSTRAINT [DF_Extras_TxtOnly]  DEFAULT ((1)) FOR [TxtOnly]
GO

ALTER TABLE [oli].[Inbox] ADD  CONSTRAINT [DF__INBOX__rowguid]  DEFAULT (newid()) FOR [InboxGuid]
GO

ALTER TABLE [oli].[Inbox] ADD  CONSTRAINT [DF_INBOX_Datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[Knoten] ADD  CONSTRAINT [DF_Knoten_KnotenGuid]  DEFAULT (newid()) FOR [KnotenGuid]
GO

ALTER TABLE [oli].[Löcher] ADD  CONSTRAINT [DF_Löcher_LochGuid]  DEFAULT (newid()) FOR [LochGuid]
GO

ALTER TABLE [oli].[metalog] ADD  CONSTRAINT [DF_metalog_zeit]  DEFAULT (getdate()) FOR [zeit]
GO

ALTER TABLE [oli].[Netz] ADD  CONSTRAINT [DF_Netz_NetzGuid]  DEFAULT (newid()) FOR [NetzGuid]
GO

ALTER TABLE [oli].[News] ADD  CONSTRAINT [DF_News_NewsGuid]  DEFAULT (newid()) FOR [NewsGuid]
GO

ALTER TABLE [oli].[News] ADD  CONSTRAINT [DF_News_Datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[PostIt] ADD  CONSTRAINT [DF_PostIt_rowguid]  DEFAULT (newid()) FOR [PostItGuid]
GO

ALTER TABLE [oli].[PostIt] ADD  CONSTRAINT [DF_PostIt_Datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[Provision] ADD  CONSTRAINT [DF_Provision_ProvisionGuid]  DEFAULT (newid()) FOR [ProvisionGuid]
GO

ALTER TABLE [oli].[Provision] ADD  CONSTRAINT [DF_Provision_Datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_S]  DEFAULT ('stamm') FOR [S]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_w]  DEFAULT ('wurzel') FOR [w]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_P]  DEFAULT ('postit') FOR [P]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_A]  DEFAULT ('angleR') FOR [A]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_x]  DEFAULT ('x') FOR [x]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_C]  DEFAULT ('code') FOR [C]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_R]  DEFAULT ('ringe') FOR [R]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_L]  DEFAULT ('löcher') FOR [L]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_T]  DEFAULT ('toplab') FOR [T]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_N]  DEFAULT ('netz') FOR [N]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_K]  DEFAULT ('knoten') FOR [K]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_B]  DEFAULT ('baum') FOR [B]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_Z]  DEFAULT ('zweig') FOR [Z]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_O]  DEFAULT ('olis') FOR [O]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_g]  DEFAULT ('get') FOR [g]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_I]  DEFAULT ('ilos') FOR [I]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_f]  DEFAULT ('fit') FOR [f]
GO

ALTER TABLE [oli].[Q] ADD  CONSTRAINT [DF_Q_S_P]  DEFAULT ('') FOR [S_P]
GO

ALTER TABLE [oli].[Ringe] ADD  CONSTRAINT [DF_Ringe_RingGuid]  DEFAULT (newid()) FOR [RingGuid]
GO

ALTER TABLE [oli].[ShortCuts] ADD  CONSTRAINT [DF_ShortCuts_ShortCutsGuid]  DEFAULT (newid()) FOR [ShortCutsGuid]
GO

ALTER TABLE [oli].[ShortCuts] ADD  CONSTRAINT [DF_ShortCuts_auto]  DEFAULT ((0)) FOR [auto]
GO

ALTER TABLE [oli].[Spiegel] ADD  CONSTRAINT [DF__Spiegel_Zeit]  DEFAULT (getdate()) FOR [zeit]
GO

ALTER TABLE [oli].[Stamm] ADD  CONSTRAINT [DF_Stamm_rowguid]  DEFAULT (newid()) FOR [StammGuid]
GO

ALTER TABLE [oli].[Stamm] ADD  CONSTRAINT [DF_Stamm_Datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[Stamm] ADD  CONSTRAINT [DF_Stamm_zuQID]  DEFAULT ((1)) FOR [zuQID]
GO

ALTER TABLE [oli].[Strings] ADD  CONSTRAINT [DF_Strings_StringsGuid]  DEFAULT (newid()) FOR [StringsGuid]
GO

ALTER TABLE [oli].[Tollis] ADD  CONSTRAINT [DF_Tollis_datum]  DEFAULT (getdate()) FOR [datum]
GO

ALTER TABLE [oli].[TopLab] ADD  CONSTRAINT [DF__TopLab__rowguid]  DEFAULT (newid()) FOR [TopLabGuid]
GO

ALTER TABLE [oli].[TopLab] ADD  CONSTRAINT [DF_TopLab_datum]  DEFAULT (getdate()) FOR [Datum]
GO

ALTER TABLE [oli].[Wurzeln] ADD  CONSTRAINT [DF_Wurzeln_StammZust]  DEFAULT ((1)) FOR [StammZust]
GO

ALTER TABLE [oli].[Wurzeln] ADD  CONSTRAINT [DF__Wurzeln_bezahlt]  DEFAULT ((0)) FOR [bezahlt]
GO

ALTER TABLE [oli].[Zweig] ADD  CONSTRAINT [DF_Zweig_ZweigGuid]  DEFAULT (newid()) FOR [ZweigGuid]
GO

ALTER TABLE [oli].[Angler]  WITH NOCHECK ADD  CONSTRAINT [FK_Angler_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Angler] CHECK CONSTRAINT [FK_Angler_Stamm]
GO

ALTER TABLE [oli].[Code]  WITH NOCHECK ADD  CONSTRAINT [FK_Code_PostIt] FOREIGN KEY([PostItGuid])
REFERENCES [oli].[PostIt] ([PostItGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Code] CHECK CONSTRAINT [FK_Code_PostIt]
GO

ALTER TABLE [oli].[Extras]  WITH NOCHECK ADD  CONSTRAINT [FK_Extras_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Extras] CHECK CONSTRAINT [FK_Extras_Stamm]
GO

ALTER TABLE [oli].[Inbox]  WITH NOCHECK ADD  CONSTRAINT [FK_Inbox_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Inbox] CHECK CONSTRAINT [FK_Inbox_Stamm]
GO

ALTER TABLE [oli].[Inbox]  WITH NOCHECK ADD  CONSTRAINT [FK_Inbox_TopLab] FOREIGN KEY([TopLabGuid])
REFERENCES [oli].[TopLab] ([TopLabGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Inbox] CHECK CONSTRAINT [FK_Inbox_TopLab]
GO

ALTER TABLE [oli].[Knoten]  WITH CHECK ADD  CONSTRAINT [FK_Knoten_Netz] FOREIGN KEY([NetzGuid])
REFERENCES [oli].[Netz] ([NetzGuid])
GO

ALTER TABLE [oli].[Knoten] CHECK CONSTRAINT [FK_Knoten_Netz]
GO

ALTER TABLE [oli].[Löcher]  WITH NOCHECK ADD  CONSTRAINT [FK_Löcher_Angler] FOREIGN KEY([AnglerGuid])
REFERENCES [oli].[Angler] ([AnglerGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Löcher] CHECK CONSTRAINT [FK_Löcher_Angler]
GO

ALTER TABLE [oli].[News]  WITH NOCHECK ADD  CONSTRAINT [FK_News_Angler] FOREIGN KEY([AnglerGuid])
REFERENCES [oli].[Angler] ([AnglerGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[News] CHECK CONSTRAINT [FK_News_Angler]
GO

ALTER TABLE [oli].[News]  WITH NOCHECK ADD  CONSTRAINT [FK_News_Code] FOREIGN KEY([CodeGuid])
REFERENCES [oli].[Code] ([CodeGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[News] CHECK CONSTRAINT [FK_News_Code]
GO

ALTER TABLE [oli].[Provision]  WITH NOCHECK ADD  CONSTRAINT [FK_Provision_PostIt] FOREIGN KEY([PostItGuid])
REFERENCES [oli].[PostIt] ([PostItGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Provision] CHECK CONSTRAINT [FK_Provision_PostIt]
GO

ALTER TABLE [oli].[Provision]  WITH NOCHECK ADD  CONSTRAINT [FK_Provision_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Provision] CHECK CONSTRAINT [FK_Provision_Stamm]
GO

ALTER TABLE [oli].[Ringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Ringe_Code] FOREIGN KEY([CodeGuid])
REFERENCES [oli].[Code] ([CodeGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Ringe] CHECK CONSTRAINT [FK_Ringe_Code]
GO

ALTER TABLE [oli].[ShortCuts]  WITH NOCHECK ADD  CONSTRAINT [FK_ShortCuts_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[ShortCuts] CHECK CONSTRAINT [FK_ShortCuts_Stamm]
GO

ALTER TABLE [oli].[Spiegel]  WITH NOCHECK ADD  CONSTRAINT [FK_Spiegel_Angler] FOREIGN KEY([AnglerGuid])
REFERENCES [oli].[Angler] ([AnglerGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Spiegel] CHECK CONSTRAINT [FK_Spiegel_Angler]
GO

ALTER TABLE [oli].[Spiegel]  WITH NOCHECK ADD  CONSTRAINT [FK_Spiegel_Code] FOREIGN KEY([CodeGuid])
REFERENCES [oli].[Code] ([CodeGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Spiegel] CHECK CONSTRAINT [FK_Spiegel_Code]
GO

ALTER TABLE [oli].[Strings]  WITH NOCHECK ADD  CONSTRAINT [FK_Strings_ShortCuts] FOREIGN KEY([ShortCutsGuid])
REFERENCES [oli].[ShortCuts] ([ShortCutsGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Strings] CHECK CONSTRAINT [FK_Strings_ShortCuts]
GO

ALTER TABLE [oli].[Tollis]  WITH NOCHECK ADD  CONSTRAINT [FK_Tollis_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Tollis] CHECK CONSTRAINT [FK_Tollis_Stamm]
GO

ALTER TABLE [oli].[Tollis]  WITH NOCHECK ADD  CONSTRAINT [FK_Tollis_TopLab] FOREIGN KEY([TopLabGuid])
REFERENCES [oli].[TopLab] ([TopLabGuid])
GO

ALTER TABLE [oli].[Tollis] CHECK CONSTRAINT [FK_Tollis_TopLab]
GO

ALTER TABLE [oli].[TopLab]  WITH NOCHECK ADD  CONSTRAINT [FK_TopLab_PostIt] FOREIGN KEY([PostItGuid])
REFERENCES [oli].[PostIt] ([PostItGuid])
GO

ALTER TABLE [oli].[TopLab] CHECK CONSTRAINT [FK_TopLab_PostIt]
GO

ALTER TABLE [oli].[TopLab]  WITH CHECK ADD  CONSTRAINT [FK_TopLab_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
GO

ALTER TABLE [oli].[TopLab] CHECK CONSTRAINT [FK_TopLab_Stamm]
GO

ALTER TABLE [oli].[TopLab]  WITH CHECK ADD  CONSTRAINT [FK_TopLab_TopLab] FOREIGN KEY([TopTopLabGuid])
REFERENCES [oli].[TopLab] ([TopLabGuid])
GO

ALTER TABLE [oli].[TopLab] CHECK CONSTRAINT [FK_TopLab_TopLab]
GO

ALTER TABLE [oli].[Wurzeln]  WITH NOCHECK ADD  CONSTRAINT [FK_Wurzeln_PostIt] FOREIGN KEY([PostItGuid])
REFERENCES [oli].[PostIt] ([PostItGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Wurzeln] CHECK CONSTRAINT [FK_Wurzeln_PostIt]
GO

ALTER TABLE [oli].[Wurzeln]  WITH NOCHECK ADD  CONSTRAINT [FK_Wurzeln_Stamm] FOREIGN KEY([StammGuid])
REFERENCES [oli].[Stamm] ([StammGuid])
ON DELETE CASCADE
GO

ALTER TABLE [oli].[Wurzeln] CHECK CONSTRAINT [FK_Wurzeln_Stamm]
GO

ALTER TABLE [oli].[Zweig]  WITH CHECK ADD  CONSTRAINT [FK_Zweig_Baum] FOREIGN KEY([BaumGuid])
REFERENCES [oli].[Baum] ([BaumGuid])
GO

ALTER TABLE [oli].[Zweig] CHECK CONSTRAINT [FK_Zweig_Baum]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Objekt:  Gespeicherte Prozedur [oli].beissen    Skriptdatum: 02.09.2003 15:16:57 ******/

CREATE         PROCEDURE [oli].[beissen] (@CodeGuid uniqueidentifier , @AnglerGuid uniqueidentifier )
AS

declare @rc int --Returncode
set @rc = 0


SET NOCOUNT ON



-- Der Code muss Ringe haben
if (
	select COUNT(*)
	from Ringe
	Where CodeGuid = @CodeGuid
) = 0
Begin
	-- print 'Fehler bei keine Ringe im Code'
	set @rc = -1
	return -1
end

-- Der Angler muss Löcher haben
if (
	select COUNT(*)
	from Löcher
	Where AnglerGuid = @anglerGuid
) = 0
Begin
	-- print 'Fehler bei keine Löcher im Angler'
	set @rc = -1
	return -1
end






-- ALLE muss müssen passen
-- wenn es ein Code.Ring gibt, für den kein passendes Angler.Loch gefunden wird ...
if (
	select COUNT(*) 
	from Ringe
	Where CodeGuid = @codeGuid
	AND OLIs=3
	AND KnotenGuid not in
		(select KnotenGuid
		from Löcher
		where AnglerGuid = @AnglerGuid
		and Löcher.ILOS >= Ringe.get
		and (Ringe.ZweigGuid is null OR Ringe.ZweigGuid=Löcher.ZweigGuid))
) > 0
Begin
	--print 'Fehler bei muss'
	set @rc = -1
	return -1
end



-- ALLE bin müssen passen
-- wenn es ein Angler.Loch gibt, für das kein Code.Ring gefunden wird ...
if (
	select COUNT(*) 
	from Löcher
	Where AnglerGuid = @AnglerGuid
	AND ILOs=3
	AND KnotenGuid not in
		(select KnotenGuid
		from Ringe
		where CodeGuid = @CodeGuid
		and Ringe.OLIs >= Löcher.fit
		and (Löcher.ZweigGuid is null OR Löcher.ZweigGuid=Ringe.ZweigGuid))
) > 0
Begin
	--print 'Fehler bei bin'
	set @rc = -1
	return -1
end

-- KEIN sollte sollte unerfüllt sein (für Markierung auch mit Baum-Zweig)
-- Wenn für ein Ringe.Baum kein Zweig in den Bäumen der Löcher gefunden wird ...
if (
	select COUNT(*)
	from ringe 
	where CodeGuid = @CodeGuid
	and OLIs = 2
	and get >= 2
	and BaumGuid is not null
	and BaumGuid not in
		(
		select BaumGuid 
		from Löcher
		Where AnglerGuid = @AnglerGuid
		and KnotenGuid in
			(
			select KnotenGuid
			from Ringe
			where CodeGuid = @CodeGuid
			and OLIs = 2
			and Löcher.ZweigGuid = Ringe.ZweigGuid
			and Löcher.ILOs >= Ringe.get
			)
		)
) > 0
Begin
	--print 'Fehler bei sollte baum>0'
	set @rc = -1
	return -1
end		



-- KEIN waere darf unerfüllt bleiben
-- Wenn für ein Löcher.Baum kein Zweig in den Bäumen der Ringe gefunden wird ...
if 
(
	select COUNT(*)
	from Löcher 
	where AnglerGuid = @AnglerGuid
	and ILOs = 2
	and fit >= 2
	and BaumGuid IS NOT NULL
	and BaumGuid not in
		(
		select BaumGuid 
		from Ringe
		Where CodeGuid = @CodeGuid
		and KnotenGuid in
			(
			select KnotenGuid
			from Löcher
			where AnglerGuid = @AnglerGuid
			and ILOs = 2
			and Ringe.ZweigGuid = Löcher.ZweigGuid
			and Ringe.OLIs >= Löcher.fit
			)
		)
) > 0
Begin
	--print 'Fehler bei waere baum > 0'
	set @rc = -1
	return -1
end	

-- KEIN sollte sollte unerfüllt bleiben (Für Markierung nur in Netz-Knoten)
-- Wenn für ein Ringe.Baum kein Zweig in dem Netz der Löcher gefunden wird ...
if 
(
	select COUNT(*)
	from ringe 
	where CodeGuid = @CodeGuid
	and OLIs = 2
	and get >= 2
	and BaumGuid is null
	and NetzGuid not in
		(
		select NetzGuid 
		from Löcher
		Where AnglerGuid = @AnglerGuid
		and KnotenGuid in
			(
			select KnotenGuid
			from Ringe
			where CodeGuid = @CodeGuid
			and OLIs = 2			and Löcher.KnotenGuid = Ringe.KnotenGuid
			and Löcher.ILOs >= Ringe.get
			)
		)
) > 0
Begin
	--print 'Fehler bei sollte baum is null'
	set @rc = -1
	return -1
end	

-- KEIN waere darf unerfüllt bleiben (Bei Markierung nur in Netz-Knoten)
-- Wenn für ein Löcher.Baum kein Zweig in dem Netz der Ringe gefunden wird ...
if 
(
	select COUNT(*)
	from Löcher 
	where AnglerGuid = @AnglerGuid
	and ILOs = 2
	and fit >= 2
	and BaumGuid is null
	and NetzGuid not in
		(
		select NetzGuid 
		from Ringe
		Where CodeGuid = @CodeGuid
		and KnotenGuid in
			(
			select KnotenGuid
			from Löcher
			where AnglerGuid = @AnglerGuid
			and ILOs = 2
			and Ringe.KnotenGuid = Löcher.KnotenGuid
			and Ringe.OLIs >= Löcher.fit
			)
		)
) > 0

Begin
	--print 'Fehler bei waere baum is null'
	set @rc = -1
	return -1
end	




if @rc=0
	-- Print 'Code ' + convert(nvarchar,@CodeGuid) + ' beisst Angler ' + convert(nvarchar,@AnglerGuid)



return @rc





SET NOCOUNT OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE       PROCEDURE [oli].[fischen] (@CodeGuid uniqueidentifier = '00000000-0000-0000-0000-000000000000' , @AnglerGuid uniqueidentifier = '00000000-0000-0000-0000-000000000000' )
AS

SET NOCOUNT ON

BEGIN TRAN

declare @rc int

-- Es können entweder CodeGuid und / oder AnglerGuid übergeben werden.
-- Wenn beide Werte = 0 sind läuft ein 'alle mit allen' Vergleichen.

if @CodeGuid = '00000000-0000-0000-0000-000000000000'
	Begin
		DECLARE Code_cursor CURSOR 
		LOCAL FAST_FORWARD
		FOR 
		SELECT CodeGuid
		FROM Code
	End
Else	
	Begin	
		DECLARE Code_cursor CURSOR 
		LOCAL FAST_FORWARD
		FOR 
		SELECT CodeGuid
		FROM Code
		Where CodeGuid = @CodeGuid
	End

if @AnglerGuid = '00000000-0000-0000-0000-000000000000'
	Begin
		DECLARE Angler_cursor CURSOR 
		LOCAL FAST_FORWARD
		FOR 
		SELECT AnglerGuid
		FROM Angler
	end
else
	Begin
		-- zuerst alle Anglereinträge aus News Tabelle löschen
		-- DELETE FROM News
		-- WHERE AnglerGuid = @AnglerGuid		

		DECLARE Angler_cursor CURSOR 
		LOCAL FAST_FORWARD
		FOR 
		SELECT AnglerGuid
		FROM Angler
		where AnglerGuid = @AnglerGuid
	end



-- Schleifenkopf Code
OPEN Code_cursor

FETCH NEXT FROM Code_cursor 
into @CodeGuid

WHILE @@FETCH_STATUS = 0
BEGIN
	--print 'Code ' + convert(nvarchar,@CodeGuid)
-- Ende Schleifenkopf Code



-- Schleifenkopf Angler
OPEN Angler_cursor

FETCH NEXT FROM Angler_cursor 
into @AnglerGuid

WHILE @@FETCH_STATUS = 0
BEGIN
	--print 'Angler ' + convert(nvarchar,@AnglerGuid)
-- Ende Schleifenkopf Angler


-------------------------------------
-- ausführen der Prozedur beissen ---
-------------------------------------
EXEC @rc = [oli].beissen @CodeGuid, @AnglerGuid

-- wenn @rc = 0 dann beisst es
--print @rc

if @rc=0
	Begin
		--print  ' beisst ' 
		if  (SELECT COUNT(*) 
			FROM Spiegel 
			where CodeGuid = @CodeGuid and AnglerGuid = @AnglerGuid	
			) = 0
			Begin
				insert
				into Spiegel
				(CodeGuid,AnglerGuid)
				VALUES (@CodeGuid,@AnglerGuid)
				--print ' eingefügt'
			end
	end
else
	Begin
		--print   ' beisst nicht' 
		if (SELECT COUNT(*) 
			FROM Spiegel 
			where CodeGuid = @CodeGuid and AnglerGuid = @AnglerGuid	
		) > 0
			Begin
				delete spiegel 
				where CodeGuid=@CodeGuid 
				and AnglerGuid=@AnglerGuid
				--print 'gelöscht'
			end
	end
-- Ende des Kernbereiches ----------------


-- Schleifenfuss Angler
   FETCH NEXT FROM Angler_cursor 
   INTO @AnglerGuid
end
CLOSE Angler_cursor
-- Ende Schleifenfuss Angler


-- Schleifenfuss Code
   FETCH NEXT FROM Code_cursor
   INTO @CodeGuid
end
CLOSE Code_cursor
-- ende Schlefenfuss Code


COMMIT TRAN


DEALLOCATE Angler_cursor
DEALLOCATE Code_cursor



SET NOCOUNT OFF
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  Stored Procedure dbo.Get_Angler_CodeGuid    Script Date: 16.09.2005 21:14:25 ******/
CREATE PROCEDURE [oli].[Get_Angler_CodeGuid](@CodeGuid uniqueidentifier)
AS SELECT     oli.Angler.*, oli.Spiegel.CodeGuid
FROM         oli.Angler INNER JOIN
                      oli.Spiegel ON oli.Angler.AnglerGuid = oli.Spiegel.AnglerGuid
WHERE     (oli.Spiegel.CodeGuid = @CodeGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Baum_BaumGuid](@BaumGuid uniqueidentifier)
AS SELECT oli.Baum.*
FROM  oli.Baum
WHERE (BaumGuid = @BaumGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Knoten_KnotenGuid](@KnotenGuid uniqueidentifier)
AS SELECT oli.Knoten.*
FROM  oli.Knoten
WHERE (KnotenGuid = @KnotenGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Knoten_NetzGuid](@NetzGuid uniqueidentifier)
AS SELECT oli.Knoten.*
FROM  oli.Knoten
WHERE (NetzGuid = @NetzGuid)
ORDER BY Knoten
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Netz_NetzGuid](@NetzGuid uniqueidentifier)
AS SELECT oli.Netz.*
FROM  oli.Netz
WHERE (NetzGuid = @NetzGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostIt_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT oli.PostIt.*
FROM  oli.PostIt
WHERE (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostIt_StammGuid](@StammGuid uniqueidentifier)
AS SELECT oli.PostIt.*
FROM  oli.Wurzeln INNER JOIN
               oli.PostIt ON oli.Wurzeln.PostItGuid = oli.PostIt.PostItGuid
WHERE (oli.Wurzeln.StammGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostIt_TopLabGuid](@TopLabGuid uniqueidentifier)
AS SELECT oli.PostIt.*
FROM  oli.PostIt INNER JOIN
               oli.TopLab ON oli.PostIt.PostItGuid = oli.TopLab.PostItGuid
WHERE (oli.TopLab.TopLabGuid = @TopLabGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostItAngler_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT StammGuid, Stamm, AnglerGuid, Angler, Sdatei, PostIt, PDatei, PostItGuid, Beschreibung, Titel
FROM  oli.PostItAngler
WHERE (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostItCode_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT CodeGuid, StammGuid, PostItGuid, CodeZust, Kommentar, gescannt, Versionsnummer, AnzA
FROM  oli.PostItCode
WHERE (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostItStamm_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT PostItGuid, bezahlt, Frist, StammGuid, Stamm, KooK, Datum, Datei, StammZust, closed
FROM  oli.PostItStamm
WHERE (PostItGuid = @PostItGuid)
ORDER BY Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostItTopLab_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT     PostItGuid, StammGuid, Stamm, sdatei, PostIt, pdatei, MittelToll, DurchToll, TopLabGuid, tdatei, Lohn, datum, TopLab, TURL, PURL, TopTopLabGuid, 
                      Titel
FROM         oli.PostItTopLab
WHERE     (PostItGuid = @PostItGuid)
ORDER BY datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_PostItTopLab_TopLabGuid](@TopLabGuid uniqueidentifier)
AS SELECT     TopLabGuid, datum, StammGuid, Stamm, sdatei, PostItGuid, PostIt, pdatei, MittelToll, DurchToll, tdatei, Lohn, TopLab, TURL, PURL, TopTopLabGuid, 
                      Titel
FROM         oli.PostItTopLab
WHERE     (TopLabGuid = @TopLabGuid)
ORDER BY datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Stamm_CodeGuid](@CodeGuid uniqueidentifier)
AS SELECT DISTINCT oli.Stamm.*
FROM  oli.Stamm INNER JOIN
               oli.Angler ON oli.Stamm.StammGuid = oli.Angler.StammGuid INNER JOIN
               oli.Spiegel ON oli.Angler.AnglerGuid = oli.Spiegel.AnglerGuid
WHERE (oli.Spiegel.CodeGuid = @CodeGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Stamm_PostItGuid](@StammGuid uniqueidentifier)
AS SELECT oli.Stamm.StammGuid, oli.Stamm.Stamm, oli.Stamm.gebDate, oli.Stamm.Tel, oli.Stamm.eMail, oli.Stamm.KooK, oli.Stamm.Datum, 
               oli.Stamm.Unterschrift, oli.Stamm.Versionsnummer, oli.Stamm.Bank, oli.Stamm.BLZ, oli.Stamm.Kto, oli.Stamm.Datei, oli.Stamm.Beschreibung, 
               oli.Stamm.Link, oli.Stamm.zuQID, oli.Wurzeln.PostItGuid
FROM  oli.Stamm INNER JOIN
               oli.Wurzeln ON oli.Stamm.StammGuid = oli.Wurzeln.StammGuid
WHERE (oli.Wurzeln.PostItGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Stamm_Stamm_Kennwort](@stamm nvarchar(50),
@kennwort nvarchar(50))
AS SELECT StammGuid, Stamm, gebDate, Tel, eMail, KooK, Datum, Unterschrift, Versionsnummer, Bank, BLZ, Kto, Datei, Beschreibung, Link, zuQID
FROM  oli.Stamm
WHERE (Stamm = @stamm) AND (Unterschrift = @kennwort) 
OR
             (Stamm = @stamm) AND (Unterschrift = '')
OR
             (Stamm = @stamm) AND (Unterschrift IS NULL)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Stamm_StammGuid](@StammGuid uniqueidentifier = '00000000-0000-0000-0000-000000000000')
AS SELECT StammGuid, Stamm, gebDate, Tel, eMail, KooK, Datum, Unterschrift, Versionsnummer, Bank, BLZ, Kto, Datei, Beschreibung, Link, zuQID
FROM  oli.Stamm
WHERE (StammGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammAngler_StammGuid](@StammGuid uniqueidentifier)
AS SELECT     StammGuid, AnglerGuid, Angler, AnzP, SumT, Beschreibung, Datum
FROM         oli.StammAngler
WHERE     (StammGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammInbox_StammGuid](@StammGuid uniqueidentifier)
AS SELECT oli.StammInbox.*
FROM  oli.StammInbox
WHERE (StammGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammNews_StammGuid](@StammGuid uniqueidentifier)
AS SELECT oli.StammNews.*
FROM  oli.StammNews
WHERE (StammGuid = @StammGuid)
ORDER BY Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  Stored Procedure oli.Get_StammPostIt_all_StammGuid    Script Date: 02.07.2005 00:54:09 ******/
CREATE PROCEDURE [oli].[Get_StammPostIt_all_StammGuid](@StammGuid uniqueidentifier)
AS SELECT     StammGuid, StammZust, bezahlt, Frist, AnzS, AnzA, AnzT, PostItGuid, PostIt, Datum, KooK, PostItZust, URL, Datei, closed, wclosed, gemailt, Titel
FROM         oli.StammPostIt
WHERE     (StammGuid = @StammGuid)
ORDER BY Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  Stored Procedure oli.Get_StammPostIt_open_StammGuid    Script Date: 02.07.2005 00:53:35 ******/
CREATE PROCEDURE [oli].[Get_StammPostIt_open_StammGuid](@StammGuid uniqueidentifier)
AS SELECT     StammGuid, StammZust, bezahlt, Frist, AnzS, AnzA, AnzT, PostItGuid, PostIt, Datum, KooK, PostItZust, URL, Datei, closed, wclosed, gemailt, Titel
FROM         oli.StammPostIt
WHERE     (StammGuid = @StammGuid) AND (closed = 0)
ORDER BY Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  Stored Procedure oli.Get_StammPostIt_StammGuid    Script Date: 02.07.2005 00:54:57 ******/
CREATE PROCEDURE [oli].[Get_StammPostIt_StammGuid](@StammGuid uniqueidentifier)
AS SELECT     StammGuid, StammZust, bezahlt, Frist, AnzS, AnzA, AnzT, PostItGuid, PostIt, Datum, KooK, PostItZust, URL, Datei, closed, wclosed, gemailt
FROM         oli.StammPostIt
WHERE     (StammGuid = @StammGuid) AND (closed = 0)
ORDER BY Datum DESC
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammPostItTopLabTollis_StammGuid_PostItGuid](@StammGuid uniqueidentifier,
@PostItGuid uniqueidentifier)
AS SELECT StammGuid, Stamm, Toll, TopLabGuid, TopLab, TStammGuid, PostItGuid, PostIt, TStamm
FROM  oli.StammPostItTopLabTollis
WHERE (StammGuid = @StammGuid) AND (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammTopLab]
AS SELECT oli.StammTopLab.*
FROM  oli.StammTopLab
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_StammTopLab_StammGuid](@StammGuid uniqueidentifier)
AS SELECT oli.StammTopLab.*
FROM  oli.StammTopLab
WHERE (StammGuid = @StammGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Wurzeln_PostItGuid](@PostItGuid uniqueidentifier)
AS SELECT oli.Wurzeln.*
FROM  oli.Wurzeln
WHERE (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Wurzeln_StammGuid_PostItGuid](@StammGuid uniqueidentifier,
@PostItGuid uniqueidentifier)
AS SELECT StammGuid, PostItGuid, StammZust, bezahlt, Frist, gemailt, closed
FROM  oli.Wurzeln
WHERE (StammGuid = @StammGuid) AND (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Zweig_BaumGuid](@BaumGuid uniqueidentifier)
AS SELECT oli.Zweig.*
FROM  oli.Zweig
WHERE (BaumGuid = @BaumGuid)
ORDER BY Zweig
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [oli].[Get_Zweig_ZweigGuid](@ZweigGuid uniqueidentifier)
AS SELECT oli.Zweig.*
FROM  oli.Zweig
WHERE (ZweigGuid = @ZweigGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/****** Object:  Stored Procedure dbo.HitPostIt    Script Date: 22.07.2004 00:01:47 ******/
CREATE PROCEDURE [oli].[HitPostIt](@PostItGuid uniqueidentifier)
AS UPDATE oli.PostIt
SET       Hits = Hits + 1
WHERE (PostItGuid = @PostItGuid)
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE     PROCEDURE [oli].[zahlen] (@sguid uniqueidentifier, @betrag real, @pguid uniqueidentifier, @frist datetime, @kommentar nvarchar(255))

AS

BEGIN TRAN

DECLARE @datum datetime
set @datum = getdate()

/* Nur wenn der Betrag != 0 ist, müssen neue Zeilen eingefügt werden */
/* ansonsten sollte wahrscheinlich nur die Frist geändert werden */
IF (@betrag <> 0)
BEGIN

	/* Den Betrag beim Stamm abziehen (Der Betrag kann auch negativ sein)*/
	UPDATE Stamm
	Set KooK = KooK - @betrag
	WHERE StammGuid = @sguid
	
	/* Eine neue Zeile in das StammKonto mit der Bewegung 'weg' */
	INSERT INTO oli.StammKonto(StammGuid, Datum, Kommentar, Betrag, PostItGuid)
	VALUES(@sguid, @datum, @kommentar, -@betrag, @pguid)


	/* Den Betrag beim PostIt dazuzählen */
	update PostIt
	Set KooK = KooK + @betrag
	WHERE PostItGuid = @pguid
	
	/* Eine neue Zeile auf das PostItKonto mit der Bewegung drauf */
	INSERT INTO oli.PostItKonto(PostItGuid, Datum, Kommentar, Betrag, StammGuid)
	VALUES(@pguid, @datum, @kommentar, @betrag, @sguid)
END


/* Den Wertübertrag als Saldo in der Wurzeltabelle speichern */
update wurzeln
Set bezahlt = bezahlt + @betrag,
frist = @frist,
gemailt = 0,
closed = 0
WHERE PostItGuid = @pguid AND StammGuid = @sguid

COMMIT TRAN
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[sysdiagrams](
	[name] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[principal_id] [int] NOT NULL,
	[diagram_id] [int] IDENTITY(1,1) NOT NULL,
	[version] [int] NULL,
	[definition] [varbinary](max) NULL,
 CONSTRAINT [PK__sysdiagr__C2B05B61A9E540AA] PRIMARY KEY CLUSTERED 
(
	[diagram_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UK_principal_name] UNIQUE NONCLUSTERED 
(
	[principal_id] ASC,
	[name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'sysdiagrams'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE FUNCTION dbo.fn_diagramobjects() 
	RETURNS int
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		declare @id_upgraddiagrams		int
		declare @id_sysdiagrams			int
		declare @id_helpdiagrams		int
		declare @id_helpdiagramdefinition	int
		declare @id_creatediagram	int
		declare @id_renamediagram	int
		declare @id_alterdiagram 	int 
		declare @id_dropdiagram		int
		declare @InstalledObjects	int

		select @InstalledObjects = 0

		select 	@id_upgraddiagrams = object_id(N'dbo.sp_upgraddiagrams'),
			@id_sysdiagrams = object_id(N'dbo.sysdiagrams'),
			@id_helpdiagrams = object_id(N'dbo.sp_helpdiagrams'),
			@id_helpdiagramdefinition = object_id(N'dbo.sp_helpdiagramdefinition'),
			@id_creatediagram = object_id(N'dbo.sp_creatediagram'),
			@id_renamediagram = object_id(N'dbo.sp_renamediagram'),
			@id_alterdiagram = object_id(N'dbo.sp_alterdiagram'), 
			@id_dropdiagram = object_id(N'dbo.sp_dropdiagram')

		if @id_upgraddiagrams is not null
			select @InstalledObjects = @InstalledObjects + 1
		if @id_sysdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 2
		if @id_helpdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 4
		if @id_helpdiagramdefinition is not null
			select @InstalledObjects = @InstalledObjects + 8
		if @id_creatediagram is not null
			select @InstalledObjects = @InstalledObjects + 16
		if @id_renamediagram is not null
			select @InstalledObjects = @InstalledObjects + 32
		if @id_alterdiagram  is not null
			select @InstalledObjects = @InstalledObjects + 64
		if @id_dropdiagram is not null
			select @InstalledObjects = @InstalledObjects + 128
		
		return @InstalledObjects 
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'FUNCTION',@level1name=N'fn_diagramobjects'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_alterdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null,
		@version 	int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId 			int
		declare @retval 		int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @ShouldChangeUID	int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid ARG', 16, 1)
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();	 
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		revert;
	
		select @ShouldChangeUID = 0
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		
		if(@DiagId IS NULL or (@IsDbo = 0 and @theId <> @UIDFound))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end
	
		if(@IsDbo <> 0)
		begin
			if(@UIDFound is null or USER_NAME(@UIDFound) is null) -- invalid principal_id
			begin
				select @ShouldChangeUID = 1 ;
			end
		end

		-- update dds data			
		update dbo.sysdiagrams set definition = @definition where diagram_id = @DiagId ;

		-- change owner
		if(@ShouldChangeUID = 1)
			update dbo.sysdiagrams set principal_id = @theId where diagram_id = @DiagId ;

		-- update dds version
		if(@version is not null)
			update dbo.sysdiagrams set version = @version where diagram_id = @DiagId ;

		return 0
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_alterdiagram'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_creatediagram
	(
		@diagramname 	sysname,
		@owner_id		int	= null, 	
		@version 		int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId int
		declare @retval int
		declare @IsDbo	int
		declare @userName sysname
		if(@version is null or @diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID(); 
		select @IsDbo = IS_MEMBER(N'db_owner');
		revert; 
		
		if @owner_id is null
		begin
			select @owner_id = @theId;
		end
		else
		begin
			if @theId <> @owner_id
			begin
				if @IsDbo = 0
				begin
					RAISERROR (N'E_INVALIDARG', 16, 1);
					return -1
				end
				select @theId = @owner_id
			end
		end
		-- next 2 line only for test, will be removed after define name unique
		if EXISTS(select diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @diagramname)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end
	
		insert into dbo.sysdiagrams(name, principal_id , version, definition)
				VALUES(@diagramname, @theId, @version, @definition) ;
		
		select @retval = @@IDENTITY 
		return @retval
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_creatediagram'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_dropdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT; 
		
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		delete from dbo.sysdiagrams where diagram_id = @DiagId;
	
		return 0;
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_dropdiagram'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_helpdiagramdefinition
	(
		@diagramname 	sysname,
		@owner_id	int	= null 		
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		set nocount on

		declare @theId 		int
		declare @IsDbo 		int
		declare @DiagId		int
		declare @UIDFound	int
	
		if(@diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner');
		if(@owner_id is null)
			select @owner_id = @theId;
		revert; 
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname;
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId ))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end

		select version, definition FROM dbo.sysdiagrams where diagram_id = @DiagId ; 
		return 0
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_helpdiagramdefinition'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_helpdiagrams
	(
		@diagramname sysname = NULL,
		@owner_id int = NULL
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		DECLARE @user sysname
		DECLARE @dboLogin bit
		EXECUTE AS CALLER;
			SET @user = USER_NAME();
			SET @dboLogin = CONVERT(bit,IS_MEMBER('db_owner'));
		REVERT;
		SELECT
			[Database] = DB_NAME(),
			[Name] = name,
			[ID] = diagram_id,
			[Owner] = USER_NAME(principal_id),
			[OwnerID] = principal_id
		FROM
			sysdiagrams
		WHERE
			(@dboLogin = 1 OR USER_NAME(principal_id) = @user) AND
			(@diagramname IS NULL OR name = @diagramname) AND
			(@owner_id IS NULL OR principal_id = @owner_id)
		ORDER BY
			4, 5, 1
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_helpdiagrams'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_renamediagram
	(
		@diagramname 		sysname,
		@owner_id		int	= null,
		@new_diagramname	sysname
	
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @DiagIdTarg		int
		declare @u_name			sysname
		if((@diagramname is null) or (@new_diagramname is null))
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT;
	
		select @u_name = USER_NAME(@owner_id)
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		-- if((@u_name is not null) and (@new_diagramname = @diagramname))	-- nothing will change
		--	return 0;
	
		if(@u_name is null)
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @new_diagramname
		else
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @owner_id and name = @new_diagramname
	
		if((@DiagIdTarg is not null) and  @DiagId <> @DiagIdTarg)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end		
	
		if(@u_name is null)
			update dbo.sysdiagrams set [name] = @new_diagramname, principal_id = @theId where diagram_id = @DiagId
		else
			update dbo.sysdiagrams set [name] = @new_diagramname where diagram_id = @DiagId
		return 0
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_renamediagram'
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	CREATE PROCEDURE dbo.sp_upgraddiagrams
	AS
	BEGIN
		IF OBJECT_ID(N'dbo.sysdiagrams') IS NOT NULL
			return 0;
	
		CREATE TABLE dbo.sysdiagrams
		(
			name sysname NOT NULL,
			principal_id int NOT NULL,	-- we may change it to varbinary(85)
			diagram_id int PRIMARY KEY IDENTITY,
			version int,
	
			definition varbinary(max)
			CONSTRAINT UK_principal_name UNIQUE
			(
				principal_id,
				name
			)
		);


		/* Add this if we need to have some form of extended properties for diagrams */
		/*
		IF OBJECT_ID(N'dbo.sysdiagram_properties') IS NULL
		BEGIN
			CREATE TABLE dbo.sysdiagram_properties
			(
				diagram_id int,
				name sysname,
				value varbinary(max) NOT NULL
			)
		END
		*/

		IF OBJECT_ID(N'dbo.dtproperties') IS NOT NULL
		begin
			insert into dbo.sysdiagrams
			(
				[name],
				[principal_id],
				[version],
				[definition]
			)
			select	 
				convert(sysname, dgnm.[uvalue]),
				DATABASE_PRINCIPAL_ID(N'dbo'),			-- will change to the sid of sa
				0,							-- zero for old format, dgdef.[version],
				dgdef.[lvalue]
			from dbo.[dtproperties] dgnm
				inner join dbo.[dtproperties] dggd on dggd.[property] = 'DtgSchemaGUID' and dggd.[objectid] = dgnm.[objectid]	
				inner join dbo.[dtproperties] dgdef on dgdef.[property] = 'DtgSchemaDATA' and dgdef.[objectid] = dgnm.[objectid]
				
			where dgnm.[property] = 'DtgSchemaNAME' and dggd.[uvalue] like N'_EA3E6268-D998-11CE-9454-00AA00A3F36E_' 
			return 2;
		end
		return 1;
	END
	
GO

EXEC sys.sp_addextendedproperty @name=N'microsoft_database_tools_support', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'PROCEDURE',@level1name=N'sp_upgraddiagrams'
GO
