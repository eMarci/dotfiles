if empty(glob('~/.vim/autoload/plug.vim'))
    silent execute '!curl -fLo ~/.vim/autoload/plug.vim --create-dirs  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
    autocmd VimEnter * PlugInstall --sync | source '~/.vimrc'
endif

call plug#begin()

Plug 'alker0/chezmoi.vim'
Plug 'nordtheme/vim'
Plug 'vim-airline/vim-airline'
Plug 'bfrg/vim-jq'

call plug#end()
