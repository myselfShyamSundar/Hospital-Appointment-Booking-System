import os
import subprocess
import time

def main():
    markdown_path = r"c:\Users\HP1\.gemini\antigravity\brain\68192ef7-c162-4f43-8e5e-02c019fc768e\detailed_project_report.md.resolved"
    html_path = r"c:\Users\HP1\OneDrive\Desktop\Hospital Appointment booking System\temp_report.html"
    pdf_path = r"c:\Users\HP1\OneDrive\Desktop\Hospital Appointment booking System\detailed_project_report.pdf"
    
    print("Reading markdown file...")
    with open(markdown_path, 'r', encoding='utf-8') as f:
        # Strip the line numbers added in the resolved view
        lines = f.readlines()
        cleaned_lines = []
        for line in lines:
            # Check if line starts with "<number>: " and strip it
            if ":" in line:
                parts = line.split(":", 1)
                if parts[0].strip().isdigit():
                    cleaned_lines.append(parts[1])
                    continue
            cleaned_lines.append(line)
        markdown_content = "".join(cleaned_lines)
    
    # HTML Template with styling and mermaid/marked rendering
    html_template = f"""<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>HealthCare Plus - Detailed Project Report</title>
    <!-- Import Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Outfit:wght@400;500;600;700;800&family=Fira+Code:wght@400;500&display=swap" rel="stylesheet">
    
    <!-- Load Marked.js and Mermaid.js -->
    <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/mermaid@10.9.1/dist/mermaid.min.js"></script>
    
    <style>
        :root {{
            --primary: #1e3a8a;
            --primary-light: #3b82f6;
            --primary-gradient: linear-gradient(135deg, #1e3a8a 0%, #3b82f6 100%);
            --text-main: #1f2937;
            --text-muted: #4b5563;
            --bg-code: #f3f4f6;
            --border-color: #e5e7eb;
            --accent-bg: #eff6ff;
        }}
        
        * {{
            box-sizing: border-box;
        }}
        
        body {{
            font-family: 'Inter', sans-serif;
            color: var(--text-main);
            line-height: 1.7;
            background-color: #ffffff;
            margin: 0;
            padding: 0;
        }}
        
        /* Layout & Spacing */
        .page-container {{
            max-width: 900px;
            margin: 0 auto;
            padding: 40px 60px;
        }}
        
        /* Headings */
        h1, h2, h3, h4, h5, h6 {{
            font-family: 'Outfit', sans-serif;
            color: var(--primary);
            font-weight: 700;
            margin-top: 1.8em;
            margin-bottom: 0.6em;
            page-break-after: avoid;
        }}
        
        h1 {{
            font-size: 2.2rem;
            border-bottom: 2px solid var(--border-color);
            padding-bottom: 10px;
            margin-top: 2.5em;
        }}
        
        h2 {{
            font-size: 1.6rem;
            border-bottom: 1px solid var(--border-color);
            padding-bottom: 6px;
        }}
        
        h3 {{
            font-size: 1.25rem;
        }}
        
        p {{
            margin-top: 0;
            margin-bottom: 1.2em;
            text-align: justify;
        }}
        
        /* Code blocks */
        pre {{
            background-color: var(--bg-code);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 16px;
            overflow-x: auto;
            margin: 20px 0;
            page-break-inside: avoid;
        }}
        
        code {{
            font-family: 'Fira Code', monospace;
            font-size: 0.9em;
            background-color: var(--bg-code);
            padding: 2px 6px;
            border-radius: 4px;
            color: #0f172a;
        }}
        
        pre code {{
            background-color: transparent;
            padding: 0;
            border-radius: 0;
            color: inherit;
        }}
        
        /* Tables */
        table {{
            width: 100%;
            border-collapse: collapse;
            margin: 24px 0;
            font-size: 0.95rem;
            page-break-inside: avoid;
        }}
        
        th, td {{
            border: 1px solid var(--border-color);
            padding: 12px 14px;
            text-align: left;
        }}
        
        th {{
            background-color: var(--accent-bg);
            color: var(--primary);
            font-weight: 600;
        }}
        
        tr:nth-child(even) {{
            background-color: #f9fafb;
        }}
        
        /* Lists */
        ul, ol {{
            margin-top: 0;
            margin-bottom: 1.2em;
            padding-left: 24px;
        }}
        
        li {{
            margin-bottom: 0.4em;
        }}
        
        /* Horizontal rules */
        hr {{
            border: 0;
            height: 1px;
            background: var(--border-color);
            margin: 40px 0;
            page-break-after: always;
        }}
        
        /* Cover Page Styling */
        .cover-page {{
            height: 95vh;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 40px 0;
            page-break-after: always;
        }}
        
        .cover-header {{
            border-left: 6px solid var(--primary-light);
            padding-left: 20px;
            margin-top: 10vh;
        }}
        
        .cover-title {{
            font-family: 'Outfit', sans-serif;
            font-size: 3rem;
            line-height: 1.2;
            color: var(--primary);
            margin: 0 0 10px 0;
            font-weight: 800;
        }}
        
        .cover-subtitle {{
            font-size: 1.5rem;
            color: var(--text-muted);
            margin: 0;
            font-weight: 400;
        }}
        
        .cover-meta {{
            margin-top: auto;
            margin-bottom: 10vh;
            font-size: 1.1rem;
        }}
        
        .cover-meta table {{
            width: 100%;
            border: none;
            margin: 0;
        }}
        
        .cover-meta td {{
            border: none;
            padding: 8px 0;
        }}
        
        .cover-meta td.label {{
            color: var(--text-muted);
            width: 30%;
            font-weight: 500;
        }}
        
        .cover-meta td.value {{
            color: var(--primary);
            font-weight: 600;
        }}
        
        /* Mermaid Diagram Container */
        .mermaid {{
            display: flex;
            justify-content: center;
            align-items: center;
            background-color: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 20px;
            margin: 24px 0;
            page-break-inside: avoid;
        }}
        
        .mermaid svg {{
            max-width: 100% !important;
            height: auto !important;
        }}
        
        /* Custom elements */
        blockquote {{
            border-left: 4px solid var(--primary-light);
            background-color: var(--accent-bg);
            margin: 20px 0;
            padding: 12px 24px;
            border-radius: 0 8px 8px 0;
        }}
        
        blockquote p {{
            margin: 0;
            font-style: italic;
        }}
        
        /* Print rules */
        @media print {{
            body {{
                font-size: 11pt;
            }}
            .page-container {{
                padding: 0;
                max-width: 100%;
            }}
            .cover-page {{
                height: 100vh;
                page-break-after: always;
            }}
            h1 {{
                page-break-before: always;
            }}
            h1:first-of-type {{
                page-break-before: avoid;
            }}
        }}
    </style>
</head>
<body>
    <!-- Hidden iframe to block load event until Mermaid is ready -->
    <iframe id="load-blocker" style="display:none;"></iframe>
    <script>
        // Start blocking the load event immediately
        const blocker = document.getElementById('load-blocker');
        blocker.contentDocument.open();
        blocker.contentDocument.write("loading");
    </script>

    <div class="page-container">
        <!-- Rendered Report Content -->
        <div id="content">Loading report...</div>
    </div>

    <!-- Raw Markdown Content -->
    <script id="markdown-content" type="text/markdown">{markdown_content}</script>

    <script>
        // Initialize Marked.js
        marked.setOptions({{
            gfm: true,
            breaks: true
        }});

        // Get and parse markdown
        const mdText = document.getElementById('markdown-content').textContent;
        
        // Split cover page from the rest of the report
        // The cover page is the content before the first horizontal rule
        const hrIndex = mdText.indexOf('---');
        let finalHtml = '';
        
        if (hrIndex !== -1) {{
            const coverPart = mdText.substring(0, hrIndex);
            const bodyPart = mdText.substring(hrIndex + 3);
            
            // Format Cover Page
            // Extract metadata fields using simple regex or manual splits
            let title = "HealthCare Plus: Hospital Appointment Scheduling and Digital Prescription Management";
            let course = "Bachelor of Technology (Computer Science & Engineering)";
            let submitted_by = "[Student Name] (Roll No: [Student Roll Number])";
            let guided_by = "[Professor/Instructor Name], Department of Computer Science & Engineering";
            let institution = "[College/University Name]";
            let academic_year = "2026-2027";
            
            // Generate cover page HTML
            finalHtml += `
            <div class="cover-page">
                <div class="cover-header">
                    <h1 class="cover-title">HealthCare Plus</h1>
                    <div class="cover-subtitle">An MVC-Based Web Portal for Hospital Appointment Scheduling and Digital Prescription Management</div>
                </div>
                <div class="cover-meta">
                    <table>
                        <tr>
                            <td class="label">Course / Degree:</td>
                            <td class="value">${{course}}</td>
                        </tr>
                        <tr>
                            <td class="label">Submitted By:</td>
                            <td class="value">${{submitted_by}}</td>
                        </tr>
                        <tr>
                            <td class="label">Under Guidance of:</td>
                            <td class="value">${{guided_by}}</td>
                        </tr>
                        <tr>
                            <td class="label">Institution:</td>
                            <td class="value">${{institution}}</td>
                        </tr>
                        <tr>
                            <td class="label">Academic Year:</td>
                            <td class="value">${{academic_year}}</td>
                        </tr>
                    </table>
                </div>
            </div>
            `;
            
            finalHtml += marked.parse(bodyPart);
        }} else {{
            finalHtml = marked.parse(mdText);
        }}
        
        document.getElementById('content').innerHTML = finalHtml;

        // Convert language-mermaid blocks to <div class="mermaid">
        document.querySelectorAll('pre code.language-mermaid').forEach((block) => {{
            const pre = block.parentElement;
            const div = document.createElement('div');
            div.className = 'mermaid';
            div.textContent = block.textContent;
            pre.replaceWith(div);
        }});

        // Initialize and render Mermaid diagrams
        mermaid.initialize({{
            startOnLoad: false,
            theme: 'default',
            securityLevel: 'loose',
            flowchart: {{
                useMaxWidth: true,
                htmlLabels: true
            }}
        }});

        // Run mermaid rendering
        mermaid.run().then(() => {{
            console.log("Mermaid diagrams rendered successfully.");
            // Stop blocking the load event to trigger printing
            blocker.contentDocument.close();
        }}).catch((err) => {{
            console.error("Mermaid rendering failed:", err);
            blocker.contentDocument.close();
        }});
    </script>
</body>
</html>
"""
    
    print("Writing HTML file...")
    with open(html_path, 'w', encoding='utf-8') as f:
        f.write(html_template)
        
    print("Converting HTML to PDF...")
    # Find chrome.exe or msedge.exe
    chrome_path = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
    if not os.path.exists(chrome_path):
        chrome_path = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
        
    if not os.path.exists(chrome_path):
        print("Error: Neither Google Chrome nor Microsoft Edge was found.")
        return

    print(f"Using browser executable at: {chrome_path}")
    
    # Run Chrome/Edge headless to print to PDF
    # --virtual-time-budget=10000 ensures it runs JS for up to 10 seconds before printing
    cmd = [
        chrome_path,
        "--headless",
        "--disable-gpu",
        "--no-sandbox",
        f"--print-to-pdf={pdf_path}",
        "--virtual-time-budget=10000",
        "--run-all-compositor-stages-before-draw",
        html_path
    ]
    
    try:
        subprocess.run(cmd, check=True)
        print(f"PDF successfully generated at: {pdf_path}")
    except subprocess.CalledProcessError as e:
        print(f"Error executing browser command: {e}")

if __name__ == "__main__":
    main()
