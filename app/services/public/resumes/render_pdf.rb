# frozen_string_literal: true

module Public
  module Resumes
    class RenderPdf < ApplicationService
      def initialize(resume:)
        @resume = resume
      end

      def call
        inner = ApplicationController.render(
          partial: "shared/resumes/vitrine",
          layout: false,
          locals: { resume: @resume, pdf_mode: true }
        )
        html = <<~HTML
          <!DOCTYPE html>
          <html lang="#{I18n.locale}">
            <head>
              <meta charset="utf-8"/>
              <title>#{ERB::Util.html_escape(@resume.slug)}</title>
              <style>
                body { font-family: 'DM Sans', 'Segoe UI', sans-serif; margin: 24px; color: #1e293b; }
              </style>
            </head>
            <body>#{inner}</body>
          </html>
        HTML
        pdf = WickedPdf.new.pdf_from_string(html, encoding: "UTF-8")
        success(pdf)
      rescue StandardError => e
        Rails.logger.error("[RenderPdf] #{e.class}: #{e.message}")
        failure(:render_failed)
      end
    end
  end
end
