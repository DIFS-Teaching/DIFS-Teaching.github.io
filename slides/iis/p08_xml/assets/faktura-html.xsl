<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:i="http://isdoc.cz/namespace/2013" exclude-result-prefixes="i">
  <xsl:template match="/i:Invoice">
    <html><body>
      <h1>Faktura <xsl:value-of select="i:ID"/></h1>
      <table>
        <tr><th>Položka</th><th>Množství</th><th>Cena bez DPH</th></tr>
        <xsl:apply-templates select="i:InvoiceLines/i:InvoiceLine"/>
      </table>
      <p>K úhradě: <xsl:value-of select="i:LegalMonetaryTotal/i:PayableAmount"/> Kč</p>
    </body></html>
  </xsl:template>

  <xsl:template match="i:InvoiceLine">
    <tr>
      <td><xsl:value-of select="i:Item/i:Description"/></td>
      <td><xsl:value-of select="concat(i:InvoicedQuantity, ' ', i:InvoicedQuantity/@unitCode)"/></td>
      <td><xsl:value-of select="i:LineExtensionAmount"/></td>
    </tr>
  </xsl:template>
</xsl:stylesheet>
