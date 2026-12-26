{ pkgs, ... }:

{
  programs.vim = {
    enable = true;
    defaultEditor = true;

    settings = {
      tabstop = 8;
      shiftwidth = 4;
      expandtab = true;
    };

    extraConfig = ''
      silent! source $VIMRUNTIME/defaults.vim
      set softtabstop=0 smarttab
      set mouse=a " after defaults.vim, which sets it too

      syntax on

      set rtp+=${pkgs.powerline}/${pkgs.python3.sitePackages}/powerline/bindings/vim
      set laststatus=2
      set t_Co=256

      set autoindent
      set smartindent

      nnoremap <expr> j (v:count == 0 ? 'gj' : 'j')
      nnoremap <expr> k (v:count == 0 ? 'gk' : 'k')
      xnoremap <expr> j (v:count == 0 ? 'gj' : 'j')
      xnoremap <expr> k (v:count == 0 ? 'gk' : 'k')

      " Keep undo history after exiting. Like swap and backups, this uses
      " ./.vim-undo first, then ~/.vim/undo.
      if exists("+undofile")
        if isdirectory($HOME . '/.vim/undo') == 0
          :silent !mkdir -p ~/.vim/undo > /dev/null 2>&1
        endif
        set undodir=./.vim-undo//
        set undodir+=~/.vim/undo//
        set undofile
      endif

      vnoremap < <gv
      vnoremap > >gv
    '';
  };

  # Powerline merges this over its default color scheme.
  xdg.configFile."powerline/colorschemes/vim/default.json".source =
    (pkgs.formats.json { }).generate "powerline-vim-colors.json"
      {
        groups.mode = {
          fg = "white";
          bg = "solarized:red";
        };
      };
}
