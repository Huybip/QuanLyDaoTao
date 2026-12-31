declare module 'pdfmake/build/pdfmake' {
  export * from 'pdfmake'
}

declare module 'pdfmake/build/vfs_fonts' {
  const pdfFonts: { pdfMake: { vfs: Record<string, string> } }
  export default pdfFonts
}
